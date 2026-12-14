import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/bus/domain/bus_entities.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_route_badge.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Một dòng theo đúng bố cục `StationTile`:
/// `[19]  → Bến xe Chợ Lớn       5 phút  >`
/// `      8–20 phút/chuyến`
class BusDepartureRow extends StatelessWidget {
  const BusDepartureRow({
    required this.departure,
    required this.next,
    required this.now,
    required this.onTap,
    super.key,
  });

  final BusDeparture departure;

  /// Giờ tới trạm gần nhất còn lại (phút trong ngày).
  final int next;
  final int now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final d = departure;
    final wait = next - now;
    final eta = switch (wait) {
      <= 0 => l.busArriving,
      < 60 => l.busInMinutes(wait),
      _ => formatClock(next),
    };
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: MetroSpacing.minTouch),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MetroSpacing.md,
            vertical: MetroSpacing.xs,
          ),
          child: Row(
            children: [
              BusRouteBadge(code: d.code),
              MetroSpacing.gapSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '→ ${d.toward}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    if (d.headway != null) ...[
                      MetroSpacing.gapXxs,
                      Text(
                        l.busEvery(d.headway!.replaceAll(' - ', '–')),
                        style: context.text.labelSmall,
                      ),
                    ],
                  ],
                ),
              ),
              MetroSpacing.gapXs,
              Text(
                eta,
                style: context.text.titleSmall?.copyWith(
                  color: wait <= 5 ? context.colors.primary : null,
                ),
              ),
              Icon(
                LucideIcons.chevronRight,
                color: context.metro.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
