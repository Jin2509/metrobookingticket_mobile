import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/bus/domain/bus_entities.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Giờ xuất bến còn lại trong hôm nay; chuyến gần nhất tô màu tuyến.
class BusTimetable extends StatelessWidget {
  const BusTimetable({
    required this.direction,
    required this.now,
    required this.color,
    super.key,
  });

  final BusDirection direction;
  final int now;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final left = [
      for (final t in direction.trips)
        if (t.start >= now) t,
    ];
    if (left.isEmpty) {
      return Text(l.busNoMoreToday, style: context.text.bodySmall);
    }
    final fg = color.computeLuminance() > .55 ? Colors.black87 : Colors.white;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.busTripsLeft(left.length), style: context.text.bodySmall),
        MetroSpacing.gapXs,
        Wrap(
          spacing: MetroSpacing.xs,
          runSpacing: MetroSpacing.xs,
          children: [
            for (final (i, t) in left.indexed)
              Container(
                width: 64,
                padding: const EdgeInsets.symmetric(vertical: MetroSpacing.xs),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == 0 ? color : context.metro.secondary,
                  borderRadius: MetroRadius.brMd,
                ),
                child: Text(
                  formatClock(t.start),
                  style: context.text.labelMedium?.copyWith(
                    color: i == 0 ? fg : null,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
