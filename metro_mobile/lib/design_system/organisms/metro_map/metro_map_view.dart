import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:metro_mobile/design_system/models/map_models.dart';
import 'package:metro_mobile/design_system/organisms/metro_map/bus_stop_layer.dart';
import 'package:metro_mobile/design_system/organisms/metro_map/line_polyline_layer.dart';
import 'package:metro_mobile/design_system/organisms/metro_map/live_train_layer.dart';
import 'package:metro_mobile/design_system/organisms/metro_map/osm_attribution.dart';
import 'package:metro_mobile/design_system/organisms/metro_map/osm_tile_layer.dart';
import 'package:metro_mobile/design_system/organisms/metro_map/place_pin_layer.dart';
import 'package:metro_mobile/design_system/organisms/metro_map/station_label_layer.dart';
import 'package:metro_mobile/design_system/organisms/metro_map/station_marker_layer.dart';
import 'package:metro_mobile/design_system/organisms/metro_map/user_location_layer.dart';
import 'package:metro_mobile/design_system/theme/metro_colors_ext.dart';

/// Bản đồ mạng lưới bằng `flutter_map` (Leaflet) + tile OSM (D2).
class MetroMapView extends StatelessWidget {
  const MetroMapView({
    required this.lines,
    required this.stations,
    this.busStops = const [],
    this.trains = const [],
    this.places = const [],
    this.selectedPlaceId,
    this.onPlaceTap,
    this.walkCenter,
    this.overlays = const [],
    this.userLocation,
    this.highlightedStationId,
    this.controller,
    this.showTiles = true,
    this.onStationTap,
    this.onMapTap,
    super.key,
  });

  /// Trung tâm TP.HCM, thấy trọn Tuyến 1.
  static const defaultCenter = LatLng(10.8100, 106.7400);

  final List<MapLineData> lines;
  final List<MapStationData> stations;
  final List<MapBusStopData> busStops;
  final List<MapTrainData> trains;

  /// Tiện ích quanh ga đang chọn.
  final List<MapPlaceData> places;
  final String? selectedPlaceId;
  final ValueChanged<String>? onPlaceTap;

  /// Tâm vòng tròn đi bộ 5 phút (ga đang chọn).
  final LatLng? walkCenter;

  /// 5 phút đi bộ, ~75 m/phút.
  static const walkRadiusMeters = 375.0;

  /// Lớp vẽ thêm phía trên (VD lớp tàu realtime tự rebuild riêng để
  /// không dựng lại marker ga mỗi giây).
  final List<Widget> overlays;
  final LatLng? userLocation;
  final String? highlightedStationId;
  final MapController? controller;
  final bool showTiles;
  final ValueChanged<String>? onStationTap;
  final ValueChanged<LatLng>? onMapTap;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: defaultCenter,
        initialZoom: 12,
        minZoom: 10,
        maxZoom: 18,
        onTap: onMapTap == null ? null : (_, p) => onMapTap!(p),
      ),
      children: [
        if (showTiles) const OsmTileLayer(),
        if (walkCenter != null)
          CircleLayer(
            circles: [
              CircleMarker(
                point: walkCenter!,
                radius: walkRadiusMeters,
                useRadiusInMeter: true,
                color: context.colors.primary.withValues(alpha: .07),
                borderColor: context.colors.primary.withValues(alpha: .35),
                borderStrokeWidth: 1.5,
              ),
            ],
          ),
        LinePolylineLayer(lines: lines),
        // Nét đứt: hướng từ vị trí đang đứng đến ga đang xem.
        if (userLocation != null && walkCenter != null)
          PolylineLayer(
            polylines: [
              Polyline(
                points: [userLocation!, walkCenter!],
                strokeWidth: 3,
                color: context.colors.primary,
                pattern: StrokePattern.dashed(segments: const [8, 6]),
              ),
            ],
          ),
        BusStopLayer(stops: busStops),
        StationMarkerLayer(
          stations: stations,
          highlightedId: highlightedStationId,
          onTap: onStationTap,
        ),
        StationLabelLayer(
          stations: stations,
          highlightedId: highlightedStationId,
        ),
        PlacePinLayer(
          places: places,
          selectedId: selectedPlaceId,
          onTap: onPlaceTap,
        ),
        if (trains.isNotEmpty) LiveTrainLayer(trains: trains),
        ...overlays,
        if (userLocation != null) UserLocationLayer(point: userLocation!),
        if (showTiles) const OsmAttribution(),
      ],
    );
  }
}
