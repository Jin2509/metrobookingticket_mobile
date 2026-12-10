import 'package:flutter/material.dart';
import 'package:metro_mobile/core/utils/geo.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/presentation/mappers/place_groups.dart';
import 'package:metro_mobile/features/network/presentation/widgets/station_detail/bus_route_chips.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// `[icon] Bệnh viện Sài Gòn / Bệnh viện · 350 m        5 phút đi bộ`.
/// Trạm buýt có thêm số hiệu tuyến.
class NearbyPlaceTile extends StatelessWidget {
  const NearbyPlaceTile({
    required this.place,
    this.selected = false,
    this.onTap,
    super.key,
  });

  final NearbyPlace place;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = place;
    final color = placeGroupColor(context, p.group);
    final meta = switch (p) {
      BusPlace() => l.kindBusStop,
      AmenityPlace(:final amenity) =>
        '${amenityKindLabel(l, amenity.kind)} · '
            '${formatDistance(amenity.distanceM.toDouble())}',
    };
    return Material(
      color: selected ? color.withValues(alpha: .08) : Colors.transparent,
      borderRadius: MetroRadius.brLg,
      child: InkWell(
        onTap: onTap,
        borderRadius: MetroRadius.brLg,
        child: Padding(
          padding: const EdgeInsets.all(MetroSpacing.xs),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: color.withValues(alpha: .12),
                child: Icon(p.icon, size: 18, color: color),
              ),
              MetroSpacing.gapSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: context.text.titleSmall),
                    Text(meta, style: context.text.bodySmall),
                    if (p is BusPlace) ...[
                      MetroSpacing.gapXxs,
                      BusRouteChips(routes: p.stop.routes),
                    ],
                  ],
                ),
              ),
              MetroSpacing.gapXs,
              Text(
                l.walkMinutes(p.walkMinutes),
                style: context.text.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
