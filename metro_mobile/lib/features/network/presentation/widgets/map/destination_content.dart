import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/core/utils/geo.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/domain/entities/network_catalog.dart';
import 'package:metro_mobile/features/network/domain/entities/place.dart';
import 'package:metro_mobile/features/network/domain/entities/station.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/controllers/nearby_controller.dart';
import 'package:metro_mobile/features/network/presentation/controllers/place_providers.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/nearby_sheet_content.dart';
import 'package:metro_mobile/features/network/presentation/widgets/map/open_directions.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Đi tới một địa điểm bất kỳ: lên ga nào, xuống ga nào, mất bao lâu.
class DestinationContent extends ConsumerWidget {
  const DestinationContent({required this.place, super.key});

  final Place place;

  /// Xa hơn mức này thì metro không còn là lựa chọn hợp lý.
  static const _farMeters = 3000;

  static (Station, double)? _nearest(NetworkCatalog c, double lat, double lng) {
    (Station, double)? best;
    for (final s in c.stations.values) {
      if (!s.active || !c.linesOf(s).any((l) => l.isOperating)) continue;
      final d = Geolocator.distanceBetween(lat, lng, s.lat, s.lng);
      if (best == null || d < best.$2) best = (s, d);
    }
    return best;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final catalog = ref.watch(catalogProvider).value;
    final origin = ref.watch(nearbyControllerProvider.select((s) => s.origin));
    final to = catalog == null ? null : _nearest(catalog, place.lat, place.lng);
    final from = catalog == null || origin == null
        ? null
        : _nearest(catalog, origin.$1, origin.$2);
    final sameStation = from != null && from.$1.id == to?.$1.id;
    final plan = from == null || to == null || sameStation
        ? null
        : ref.watch(routePlanProvider((from.$1.id, to.$1.id))).value;
    final details = Padding(
      padding: MetroSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(place.name, style: context.text.titleLarge)),
              IconButton(
                tooltip: l.close,
                icon: const Icon(LucideIcons.x),
                onPressed: ref.read(destinationProvider.notifier).clear,
              ),
            ],
          ),
          Text(place.address, style: context.text.bodySmall),
          MetroSpacing.gapSm,
          if (from != null)
            Text(l.originNearest(from.$1.name, formatDistance(from.$2))),
          if (to != null)
            Text(l.destinationNearest(to.$1.name, formatDistance(to.$2))),
          if (to != null && to.$2 > _farMeters)
            Text(
              l.tooFarFromMetro(formatDistance(to.$2)),
              style: context.text.bodySmall,
            ),
          if (sameStation) Text(l.walkIsEnough),
          if (plan != null) ...[
            MetroSpacing.gapSm,
            RouteSummaryBar(
              fare: plan.fare,
              minutes: plan.minutes,
              stationCount: plan.stationCount,
              transfers: plan.transfers,
            ),
            MetroSpacing.gapSm,
            MetroButton(
              label: l.buyTicket,
              variant: MetroButtonVariant.secondary,
              expand: true,
              onPressed: () =>
                  context.push(Routes.buy(from: plan.fromId, to: plan.toId)),
            ),
          ],
          MetroSpacing.gapSm,
          MetroButton(
            label: l.openInMaps,
            icon: LucideIcons.navigation,
            expand: true,
            onPressed: () =>
                openDirections(context, place.lat, place.lng, mode: 'transit'),
          ),
        ],
      ),
    );
    // Chưa có vị trí: dùng lại khối xin quyền, chọn trên bản đồ.
    return Column(
      children: [
        details,
        if (origin == null) ...[MetroSpacing.gapSm, const NearbySheetContent()],
      ],
    );
  }
}
