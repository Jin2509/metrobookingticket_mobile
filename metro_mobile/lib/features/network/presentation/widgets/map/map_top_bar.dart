import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/forecast/presentation/widgets/map_crowd_legend.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/controllers/map_filter_controller.dart';
import 'package:metro_mobile/features/network/presentation/controllers/map_panel_controller.dart';
import 'package:metro_mobile/features/network/presentation/mappers/network_view_mappers.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/map_search_pill.dart';
import 'package:metro_mobile/features/network/presentation/widgets/search/open_where_to.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Ô tìm kiếm và chip tuyến nổi trên bản đồ (UC5-01 A1).
class MapTopBar extends ConsumerWidget {
  const MapTopBar({super.key});

  Future<void> _search(BuildContext context, WidgetRef ref) => openWhereTo(
    context,
    ref,
    onStation: ref.read(mapPanelProvider.notifier).selectStation,
    // Đang ở bản đồ: bỏ ga đang chọn để thấy lộ trình tới điểm đến.
    onPlace: ref.read(mapPanelProvider.notifier).clear,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lines = ref.watch(catalogProvider).value?.lines ?? const [];
    final lineId = ref.watch(mapFilterProvider.select((f) => f.lineId));
    final ctrl = ref.read(mapFilterProvider.notifier);
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetroSpacing.gapXs,
          Padding(
            padding: MetroSpacing.screenPadding,
            child: Row(
              children: [
                Expanded(
                  child: MapSearchPill(onTap: () => _search(context, ref)),
                ),
              ],
            ),
          ),
          MetroSpacing.gapXs,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: MetroSpacing.screenPadding,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(context.l10n.all),
                  showCheckmark: false,
                  selected: lineId == null,
                  onSelected: (_) => ctrl.selectLine(null),
                ),
                for (final l in lines) ...[
                  MetroSpacing.gapXs,
                  LineChip(
                    line: l.badge,
                    selected: lineId == l.id,
                    onTap: () => ctrl.selectLine(l.id),
                  ),
                ],
              ],
            ),
          ),
          const MapCrowdLegend(),
        ],
      ),
    );
  }
}
