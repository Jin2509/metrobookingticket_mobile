import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/forecast/domain/entities/station_forecast.dart';
import 'package:metro_mobile/features/forecast/forecast_providers.dart';
import 'package:metro_mobile/features/forecast/presentation/widgets/forecast_format.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Cảnh báo đông trong ga, kẹt xe quanh ga và nên làm gì lúc này.
class StationCrowdAlert extends ConsumerWidget {
  const StationCrowdAlert({required this.stationId, super.key});

  final String stationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(stationForecastProvider(stationId)).value;
    if (f == null) return const SizedBox.shrink();
    final l = context.l10n;
    final hour = forecastNow().hour;
    final level = f.levelAt(hour);
    final active = f.activePeak(hour);
    final next = f.nextPeak(hour);
    final advice = active != null
        ? l.crowdAdvicePeak(forecastHour(active.toHour))
        : next != null && next.fromHour - hour <= 2
        ? l.crowdAdviceSoon(forecastHour(next.fromHour))
        : l.crowdAdviceCalm;
    final color = forecastColor(context, level);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: MetroRadius.brLg,
      ),
      child: Padding(
        padding: const EdgeInsets.all(MetroSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  level == ForecastLevel.high
                      ? LucideIcons.triangleAlert
                      : LucideIcons.users,
                  size: 18,
                  color: color,
                ),
                MetroSpacing.gapXs,
                Expanded(
                  child: Text(
                    l.crowdNow(forecastLevelLabel(l, level)),
                    style: context.text.titleSmall,
                  ),
                ),
              ],
            ),
            MetroSpacing.gapXxs,
            Text(advice, style: context.text.bodyMedium),
            if (f.road == ForecastLevel.high)
              Text(l.crowdRoadAdvice, style: context.text.bodyMedium),
            MetroSpacing.gapXxs,
            Text(l.forecastEstimate, style: context.text.labelSmall),
          ],
        ),
      ),
    );
  }
}
