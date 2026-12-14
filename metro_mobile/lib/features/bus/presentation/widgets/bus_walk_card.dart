import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/core/permissions/location_consent.dart';
import 'package:metro_mobile/core/utils/geo.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/bus/bus_providers.dart';
import 'package:metro_mobile/features/bus/domain/bus_entities.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_route_map_panel.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/open_directions.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// "Đi bộ tới trạm X · 350 m · khoảng 5 phút" theo đường phố thật, từ vị trí
/// GPS hiện tại; nút Chỉ đường mở Google Maps dẫn đường từng bước.
class BusWalkCard extends ConsumerWidget {
  const BusWalkCard({required this.stop, super.key});

  final BusStopPoint stop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final loc = ref.watch(busLocationProvider).value;
    final String info;
    if (loc is LocationGranted) {
      final straight = distanceMeters(loc.lat, loc.lng, stop.lat, stop.lng);
      info = switch (ref.watch(walkRouteProvider(walkKey(loc, stop)))) {
        AsyncData(:final value) => l.busWalkInfo(
          formatDistance(value.meters),
          math.max(1, (value.seconds / 60).round()),
        ),
        AsyncError() => l.busWalkStraight(formatDistance(straight)),
        _ => formatDistance(straight),
      };
    } else {
      info = l.busWalkNeedLocation;
    }
    return MetroCard(
      padding: const EdgeInsets.symmetric(
        horizontal: MetroSpacing.md,
        vertical: MetroSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(LucideIcons.footprints, color: context.colors.primary),
          MetroSpacing.gapSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.busWalkTo(stop.name), style: context.text.titleSmall),
                Text(info, style: context.text.labelSmall),
              ],
            ),
          ),
          MetroSpacing.gapXs,
          if (loc is LocationGranted)
            FilledButton.tonal(
              onPressed: () => openDirections(context, stop.lat, stop.lng),
              child: Text(l.busDirections),
            )
          else
            FilledButton.tonal(
              onPressed: () => ref.invalidate(busLocationProvider),
              child: Text(l.busAllowLocation),
            ),
        ],
      ),
    );
  }
}
