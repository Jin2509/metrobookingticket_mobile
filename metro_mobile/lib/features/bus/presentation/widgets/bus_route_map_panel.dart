import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/core/permissions/location_consent.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/bus/bus_providers.dart';
import 'package:metro_mobile/features/bus/domain/bus_entities.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_route_map.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/mappers/network_view_mappers.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Bản đồ tuyến + vị trí GPS thật của người dùng (cập nhật khi di chuyển)
/// và đường đi bộ tới trạm đón [board]. Nút góc phải đưa camera về vị trí.
class BusRouteMapPanel extends ConsumerWidget {
  const BusRouteMapPanel({
    required this.mapKey,
    required this.variant,
    required this.controller,
    this.focusedStop,
    this.board,
    super.key,
  });

  final String mapKey;
  final BusPathVariant variant;
  final MapController controller;
  final int? focusedStop;

  /// Chỉ số trạm đón trong [variant] (mở từ danh sách xe sắp đến).
  final int? board;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = ref.watch(busLocationProvider).value;
    final me = loc is LocationGranted ? LatLng(loc.lat, loc.lng) : null;
    final stop = board == null ? null : variant.stops[board!];
    final to = stop == null ? null : LatLng(stop.lat, stop.lng);
    final walk = me == null || stop == null
        ? null
        : ref.watch(walkRouteProvider(walkKey(loc! as LocationGranted, stop)));
    final walkPts = me == null || to == null
        ? const <LatLng>[]
        : [me, ...?walk?.value?.points.map((p) => LatLng(p.$1, p.$2)), to];
    return Stack(
      children: [
        BusRouteMap(
          key: ValueKey('$mapKey-${me != null}'),
          variant: variant,
          color: context.colors.primary,
          metroLines: ref.watch(catalogProvider).value?.mapLines() ?? const [],
          controller: controller,
          focusedStop: focusedStop ?? board,
          user: me,
          walk: walkPts,
        ),
        Positioned(
          top: MetroSpacing.xs,
          right: MetroSpacing.xs,
          child: IconButton.filledTonal(
            icon: const Icon(LucideIcons.locateFixed),
            tooltip: context.l10n.busMyLocation,
            onPressed: me == null
                ? () => ref.invalidate(busLocationProvider)
                : () => controller.fitCamera(
                    CameraFit.coordinates(
                      coordinates: [me, ?to],
                      padding: const EdgeInsets.all(48),
                      maxZoom: 17,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Khoá provider đường đi bộ: điểm xuất phát làm tròn ~50 m.
({double fromLat, double fromLng, double toLat, double toLng}) walkKey(
  LocationGranted me,
  BusStopPoint stop,
) => (
  fromLat: busGridRound(me.lat),
  fromLng: busGridRound(me.lng),
  toLat: stop.lat,
  toLng: stop.lng,
);
