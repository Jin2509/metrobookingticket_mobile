import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/core/utils/vn_text.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/domain/entities/station.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/widgets/search/place_results.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Ô "Bạn muốn đi đâu?": gợi ý ga và địa điểm bất kỳ. Trả về [Station] hoặc
/// `Place` đã chọn, `null` khi đóng.
Future<Object?> showWhereTo(BuildContext context) =>
    showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (_) =>
          const FractionallySizedBox(heightFactor: .92, child: _WhereTo()),
    );

class _WhereTo extends ConsumerStatefulWidget {
  const _WhereTo();

  @override
  ConsumerState<_WhereTo> createState() => _WhereToState();
}

class _WhereToState extends ConsumerState<_WhereTo> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final catalog = ref.watch(catalogProvider).value;
    final key = _query.trim();
    final stations = <Station>[
      for (final s in catalog?.stations.values ?? const <Station>[])
        if (vnContains(s.name, key)) s,
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(MetroSpacing.md),
            child: TextField(
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l.mapSearchHint,
                prefixIcon: const Icon(LucideIcons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView(
              padding: MetroSpacing.screenPadding,
              children: [
                if (_query.trim().length >= 3)
                  PlaceResults(query: _query.trim()),
                if (stations.isNotEmpty)
                  Text(l.stationsSection, style: context.text.titleSmall),
                for (final s in stations)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(LucideIcons.trainFront),
                    title: Text(s.name),
                    onTap: () => Navigator.of(context).pop(s),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
