import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/controllers/map_panel_controller.dart';
import 'package:metro_mobile/features/network/presentation/mappers/network_view_mappers.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Tên ga, các tuyến đi qua và nút đóng.
class StationSheetHeader extends ConsumerWidget {
  const StationSheetHeader({required this.stationId, super.key});

  final String stationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider).value;
    final station = catalog?.station(stationId);
    if (catalog == null || station == null) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.stationName(station.name),
                style: context.text.titleLarge,
              ),
              MetroSpacing.gapXxs,
              Wrap(
                spacing: MetroSpacing.xxs,
                runSpacing: MetroSpacing.xxs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final line in catalog.linesOf(station))
                    LineChip(line: line.badge),
                  if (!station.active)
                    Text(
                      context.l10n.stationClosed,
                      style: context.text.labelSmall,
                    ),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: context.l10n.close,
          icon: const Icon(LucideIcons.x),
          onPressed: ref.read(mapPanelProvider.notifier).clear,
        ),
      ],
    );
  }
}
