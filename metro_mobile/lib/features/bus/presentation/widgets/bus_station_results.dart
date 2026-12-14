import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/mappers/network_view_mappers.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Kết quả khi gõ tìm: các ga metro khớp tên, dùng `StationTile` như mọi
/// danh sách ga khác trong app. Chạm để xem xe buýt quanh ga.
class BusStationResults extends ConsumerWidget {
  const BusStationResults({
    required this.query,
    required this.onPick,
    super.key,
  });

  final String query;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = query.trim().toLowerCase();
    final catalog = ref.watch(catalogProvider).value;
    final stations = [
      ...?catalog?.stations.values.where(
        (s) => s.name.toLowerCase().contains(q),
      ),
    ];
    if (catalog == null || stations.isEmpty) {
      return EmptyState(
        icon: LucideIcons.searchX,
        title: context.l10n.busNoStationMatch,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: MetroSpacing.fabClearance),
      itemCount: stations.length,
      itemBuilder: (_, i) => StationTile(
        station: catalog.option(stations[i]),
        onTap: () => onPick(stations[i].id),
      ),
    );
  }
}
