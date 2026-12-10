import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/live_trains/presentation/controllers/station_arrivals_provider.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/widgets/station_detail/arrivals_card.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Chuyến gần nhất mỗi hướng. Chưa có dữ liệu thì ẩn.
class StationNextTrain extends ConsumerWidget {
  const StationNextTrain({required this.stationId, super.key});

  final String stationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider).value;
    final arrivals = ref.watch(stationArrivalsProvider(stationId)).value;
    if (catalog == null || arrivals == null || arrivals.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        for (final a in arrivals)
          Row(
            children: [
              Icon(
                LucideIcons.trainFront,
                size: 16,
                color: context.colors.primary,
              ),
              MetroSpacing.gapXs,
              Expanded(
                child: Text(
                  context.l10n.trainTowards(
                    catalog.station(a.headsignStationId)?.name ?? '',
                  ),
                  style: context.text.bodyMedium,
                ),
              ),
              Text(
                ArrivalsCard.eta(context.l10n, a.etaSecs.first),
                style: context.text.titleSmall?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
