import 'package:dio/dio.dart';
import 'package:metro_mobile/core/network/api_exception.dart';
import 'package:metro_mobile/features/bus/domain/bus_entities.dart';

typedef _Json = Map<String, dynamic>;

/// API xe buýt của backend (nguồn EBMS TP.HCM), chỉ đọc.
class BusRemoteSource {
  const BusRemoteSource(this._dio);
  final Dio _dio;

  static const _base = '/api/v1/bus';

  Future<T> _get<T>(String path) async {
    try {
      return (await _dio.get<T>('$_base$path')).data as T;
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<BusSchedule> schedule(String route) async {
    final j = await _get<_Json>(
      '/routes/${Uri.encodeComponent(route)}/schedule',
    );
    return BusSchedule(
      routeId: _s(j['routeId']) ?? route,
      code: _s(j['code']) ?? route,
      name: _s(j['name']) ?? '',
      color: _color(_s(j['color'])),
      type: _s(j['type']),
      distanceKm: (j['distanceKm'] as num?)?.toDouble(),
      operator: _s(j['operator']),
      operationTime: _s(j['operationTime']),
      headway: _s(j['headway']),
      tripMinutes: (j['tripMinutes'] as num?)?.toInt(),
      tripsPerDay: (j['tripsPerDay'] as num?)?.toInt(),
      fares: [for (final f in (j['fares'] as List? ?? const [])) '$f'],
      directions: [
        for (final d in (j['directions'] as List? ?? const []).cast<_Json>())
          BusDirection(
            outbound: d['outbound'] == true,
            startStop: _s(d['startStop']) ?? '',
            endStop: _s(d['endStop']) ?? '',
            operationTime: _s(d['operationTime']),
            headway: _s(d['headway']),
            runningMinutes: (d['runningMinutes'] as num?)?.toInt(),
            applyDates: _s(d['applyDates']),
            path: _s(d['path']),
            trips: [
              for (final t in (d['trips'] as List? ?? const []).cast<_Json>())
                if (parseClock(_s(t['start'])) case final start?)
                  BusTrip(start: start, end: _end(start, _s(t['end']))),
            ],
          ),
      ],
    );
  }

  Future<BusRouteGeo> geo(String route) async {
    final j = await _get<_Json>('/routes/${Uri.encodeComponent(route)}');
    final variants = (j['variants'] as List? ?? const []).cast<_Json>();
    BusPathVariant pick({required bool outbound}) {
      final v = variants.where((v) => v['outbound'] == outbound);
      if (v.isEmpty) return BusPathVariant.empty;
      return BusPathVariant(
        stops: [
          for (final s in (v.first['stops'] as List? ?? const []).cast<_Json>())
            if (_num(s['latitude']) case final lat?)
              if (_num(s['longitude']) case final lng?)
                BusStopPoint(
                  stopId: _s(s['stopId']),
                  name: _s(s['name']) ?? '',
                  lat: lat,
                  lng: lng,
                ),
        ],
        path: [
          for (final p in (v.first['path'] as List? ?? const []).cast<_Json>())
            if (_num(p['lat']) case final lat?)
              if (_num(p['lng']) case final lng?) (lat, lng),
        ],
      );
    }

    return BusRouteGeo(
      outbound: pick(outbound: true),
      inbound: pick(outbound: false),
    );
  }

  /// Xe sắp đến các trạm quanh ga [stationId], chuyến gần nhất trước.
  Future<List<BusDeparture>> departures(String stationId) =>
      _departures('/api/v1/stations/$stationId/bus/departures');

  /// Xe sắp đến các trạm quanh vị trí người dùng.
  Future<List<BusDeparture>> departuresNear(double lat, double lng) =>
      _departures('/api/v1/bus/departures', {'lat': lat, 'lng': lng});

  Future<List<BusDeparture>> _departures(
    String path, [
    Map<String, dynamic>? query,
  ]) async {
    try {
      final res = await _dio.get<List<dynamic>>(path, queryParameters: query);
      return [
        for (final j in (res.data ?? const []).cast<_Json>())
          BusDeparture(
            routeId: _s(j['routeId']) ?? '',
            code: _s(j['code']) ?? '',
            toward: _s(j['toward']) ?? '',
            outbound: j['outbound'] != false,
            headway: _s(j['headway']),
            stopId: _s(j['stopId']),
            stopName: _s(j['stopName']),
            stopLat: _num(j['stopLat']),
            stopLng: _num(j['stopLng']),
            times: [
              for (final t in (j['times'] as List? ?? const []))
                ?parseClock('$t'),
            ],
          ),
      ];
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  static double? _num(Object? v) =>
      v is num ? v.toDouble() : double.tryParse('${v ?? ''}');

  /// Chuyến qua nửa đêm: giờ tới nhỏ hơn giờ đi thì cộng thêm một ngày.
  static int? _end(int start, String? end) {
    final e = parseClock(end);
    if (e == null) return null;
    return e < start ? e + 24 * 60 : e;
  }

  static String? _s(Object? v) {
    final s = v?.toString().trim();
    return s == null || s.isEmpty ? null : s;
  }

  static int? _color(String? hex) {
    final h = hex?.replaceFirst('#', '');
    if (h == null || h.length != 6) return null;
    final v = int.tryParse(h, radix: 16);
    return v == null ? null : 0xFF000000 | v;
  }
}
