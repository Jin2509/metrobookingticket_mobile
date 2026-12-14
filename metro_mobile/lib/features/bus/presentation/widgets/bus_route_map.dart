import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/design_system/organisms/metro_map/osm_tile_layer.dart';
import 'package:metro_mobile/features/bus/domain/bus_entities.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_map_markers.dart';
import 'package:metro_mobile/features/network/network_providers.dart';

/// Bản đồ riêng của một tuyến buýt: đường xe chạy và trạm dừng (màu chủ
/// đạo), mạng metro mờ phía dưới. Tự căn khung theo tuyến.
class BusRouteMap extends ConsumerWidget {
  const BusRouteMap({
    required this.variant,
    required this.color,
    required this.metroLines,
    required this.controller,
    this.focusedStop,
    this.user,
    this.walk = const [],
    super.key,
  });

  final BusPathVariant variant;
  final Color color;

  /// Mạng metro, vẽ mờ một màu để làm nền định hướng.
  final List<MapLineData> metroLines;
  final MapController controller;

  /// Trạm đang chọn trong danh sách (to hơn, có nhãn).
  final int? focusedStop;

  /// Vị trí GPS hiện tại và đường đi bộ tới trạm đón (nếu có).
  final LatLng? user;
  final List<LatLng> walk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stops = [for (final s in variant.stops) LatLng(s.lat, s.lng)];
    final path = variant.path.isNotEmpty
        ? [for (final (lat, lng) in variant.path) LatLng(lat, lng)]
        : stops;
    final focus = focusedStop == null ? null : stops[focusedStop!];
    final fitPoints = user != null && focus != null
        ? [user!, focus, ...walk]
        : path.length >= 2
        ? path
        : stops;
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: MetroMapView.defaultCenter,
        initialZoom: 12,
        minZoom: 9,
        maxZoom: 18,
        initialCameraFit: fitPoints.length < 2
            ? null
            : CameraFit.coordinates(
                coordinates: fitPoints,
                padding: const EdgeInsets.all(40),
                maxZoom: 17,
              ),
      ),
      children: [
        if (ref.watch(mapTilesEnabledProvider)) const OsmTileLayer(),
        PolylineLayer(
          polylines: [
            for (final l in metroLines)
              Polyline(
                points: l.points,
                color: context.metro.mutedForeground.withValues(alpha: .5),
                strokeWidth: 4,
                pattern: l.planned
                    ? StrokePattern.dashed(segments: const [10, 8])
                    : const StrokePattern.solid(),
              ),
            if (path.length >= 2)
              Polyline(
                points: path,
                color: color,
                strokeWidth: 5,
                borderColor: Colors.white,
                borderStrokeWidth: 1.5,
              ),
            if (walk.length >= 2)
              Polyline(
                points: walk,
                color: context.colors.primary,
                strokeWidth: 4,
                pattern: const StrokePattern.dotted(),
              ),
          ],
        ),
        MarkerLayer(
          markers: [
            for (final (i, p) in stops.indexed)
              Marker(
                point: p,
                width: i == focusedStop ? 22 : 12,
                height: i == focusedStop ? 22 : 12,
                child: BusStopDot(
                  color: color,
                  filled: i == 0 || i == stops.length - 1 || i == focusedStop,
                ),
              ),
            if (user != null)
              Marker(
                point: user!,
                width: 28,
                height: 28,
                child: const BusMeDot(),
              ),
          ],
        ),
        // Ghi nguồn bắt buộc của tile OSM, để thật nhỏ.
        Align(
          alignment: Alignment.bottomRight,
          child: Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            color: Colors.white.withValues(alpha: .7),
            child: Text(
              '© OpenStreetMap',
              style: context.text.labelSmall?.copyWith(color: Colors.black54),
            ),
          ),
        ),
      ],
    );
  }
}
