import 'package:dio/dio.dart';

/// Đường đi bộ thật theo mạng đường phố OpenStreetMap (OSRM, profile foot).
class WalkRoute {
  const WalkRoute({
    required this.points,
    required this.meters,
    required this.seconds,
  });

  /// Các điểm (lat, lng) từ điểm xuất phát tới đích.
  final List<(double, double)> points;
  final double meters;
  final double seconds;
}

/// Gọi máy chủ OSRM đi bộ công khai của FOSSGIS. Chỉ gửi hai toạ độ đầu
/// cuối; không gửi định danh người dùng.
class WalkRouteSource {
  WalkRouteSource([Dio? dio])
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://routing.openstreetmap.de/routed-foot',
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 8),
            ),
          );

  final Dio _dio;

  Future<WalkRoute> route(
    double fromLat,
    double fromLng,
    double toLat,
    double toLng,
  ) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/route/v1/foot/$fromLng,$fromLat;$toLng,$toLat',
      queryParameters: {'overview': 'full', 'geometries': 'geojson'},
    );
    final routes = res.data?['routes'] as List? ?? const [];
    if (routes.isEmpty) throw StateError('no walking route');
    final r = routes.first as Map<String, dynamic>;
    final coords =
        (r['geometry'] as Map<String, dynamic>?)?['coordinates'] as List? ??
        const [];
    return WalkRoute(
      points: [
        for (final c in coords.cast<List<dynamic>>())
          ((c[1] as num).toDouble(), (c[0] as num).toDouble()),
      ],
      meters: (r['distance'] as num?)?.toDouble() ?? 0,
      seconds: (r['duration'] as num?)?.toDouble() ?? 0,
    );
  }
}
