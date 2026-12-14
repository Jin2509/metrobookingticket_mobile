import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/bus/domain/bus_entities.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Một dòng: giờ chuyến tới (to, màu tuyến) và còn bao nhiêu phút.
class BusNextTripCard extends StatelessWidget {
  const BusNextTripCard({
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
    final i = direction.nextIndex(now);
    if (i == null) {
      return Text(l.busNoMoreToday, style: context.text.titleSmall);
    }
    final t = direction.trips[i];
    final wait = t.start - now;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(l.busNextLabel, style: context.text.bodySmall),
        MetroSpacing.gapXs,
        Text(
          formatClock(t.start),
          style: context.text.titleMedium?.copyWith(color: color),
        ),
        MetroSpacing.gapXs,
        Expanded(
          child: Text(
            wait <= 0 ? l.busDepartsNow : l.busDepartsIn(wait),
            style: context.text.bodyMedium,
          ),
        ),
      ],
    );
  }
}
