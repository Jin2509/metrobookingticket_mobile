import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/bus/bus_providers.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_departures_list.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_near_me_view.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_station_results.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Xe buýt sắp đến. Mặc định: quanh vị trí người dùng. Gõ tìm thì hiện các
/// ga khớp; chọn ga thì hiện xe sắp đến quanh ga đó.
class BusRoutesScreen extends ConsumerStatefulWidget {
  const BusRoutesScreen({super.key});

  @override
  ConsumerState<BusRoutesScreen> createState() => _BusRoutesScreenState();
}

class _BusRoutesScreenState extends ConsumerState<BusRoutesScreen> {
  final _search = TextEditingController();
  String _q = '';
  String? _station;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _pick(String id) {
    FocusScope.of(context).unfocus();
    _search.clear();
    setState(() {
      _q = '';
      _station = id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final id = _station;
    final name = id == null
        ? null
        : ref.watch(catalogProvider).value?.station(id)?.name;
    return Scaffold(
      appBar: AppBar(title: Text(l.busTitle)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: MetroTextField(
              controller: _search,
              hint: l.busSearchStationHint,
              prefixIcon: LucideIcons.search,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _q = v),
            ),
          ),
          Expanded(
            child: _q.trim().isNotEmpty
                ? BusStationResults(query: _q, onPick: _pick)
                : id == null
                ? const BusNearMeView()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BusListHeader(
                        icon: LucideIcons.trainFront,
                        title: l.busAroundStation(name ?? ''),
                        onClose: () => setState(() => _station = null),
                      ),
                      Expanded(
                        child: BusDeparturesList(
                          value: ref.watch(busDeparturesProvider(id)),
                          onRefresh: () =>
                              ref.refresh(busDeparturesProvider(id).future),
                          emptyText: l.busNoneSoon,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
