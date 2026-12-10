import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/presentation/controllers/map_filter_controller.dart';
import 'package:metro_mobile/features/network/presentation/controllers/map_panel_controller.dart';
import 'package:metro_mobile/features/network/presentation/controllers/nearby_controller.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/map_round_button.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Cột nút bên phải: lớp buýt, lớp độ đông, vị trí của tôi (UC5-02).
class MapSideButtons extends ConsumerWidget {
  const MapSideButtons({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final filter = ref.watch(mapFilterProvider);
    final ctrl = ref.read(mapFilterProvider.notifier);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MapRoundButton(
          icon: LucideIcons.bus,
          tooltip: l.bus,
          color: context.metro.bus,
          selected: filter.showBus,
          onPressed: ctrl.toggleBus,
        ),
        MetroSpacing.gapXs,
        MapRoundButton(
          icon: LucideIcons.users,
          tooltip: l.forecastMapChip,
          color: context.metro.accent,
          selected: filter.showCrowd,
          onPressed: ctrl.toggleCrowd,
        ),
        MetroSpacing.gapXs,
        MapRoundButton(
          icon: LucideIcons.locateFixed,
          tooltip: l.findNearby,
          color: context.colors.primary,
          onPressed: () {
            // Kết quả nằm ở ngăn Ga gần bạn nên bỏ chọn ga trước.
            ref.read(mapPanelProvider.notifier).clear();
            unawaited(ref.read(nearbyControllerProvider.notifier).locate());
          },
        ),
      ],
    );
  }
}
