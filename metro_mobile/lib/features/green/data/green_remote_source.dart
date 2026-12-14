import 'package:dio/dio.dart';
import 'package:metro_mobile/core/network/api_exception.dart';
import 'package:metro_mobile/features/green/domain/green_impact.dart';

typedef _Json = Map<String, Object?>;

/// Hành trình xanh và ví CPoint: một nguồn duy nhất là backend.
class GreenRemoteSource {
  const GreenRemoteSource(this._dio);

  final Dio _dio;

  Future<_Json> _get(String path) async {
    try {
      return (await _dio.get<_Json>('/api/v1$path')).data!;
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  static int _int(Object? v) => (v as num?)?.toInt() ?? 0;
  static double _double(Object? v) => (v as num?)?.toDouble() ?? 0;

  Future<int> balance() async =>
      _int((await _get('/me/loyalty'))['pointsBalance']);

  Future<GreenSummary> summary() async {
    final [j, wallet] = await Future.wait([
      _get('/me/green-journey'),
      _get('/me/loyalty'),
    ], eagerError: true);
    final all = j['allTime']! as _Json;
    final month = j['thisMonth']! as _Json;
    return GreenSummary(
      trips: _int(all['trips']),
      km: _double(all['distanceKm']),
      savedKg: _double(all['co2SavedKg']),
      monthTrips: _int(month['trips']),
      monthKm: _double(month['distanceKm']),
      monthSavedKg: _double(month['co2SavedKg']),
      cpoint: _int(wallet['pointsBalance']),
    );
  }

  Future<GreenRules> rules() async {
    final j = await _get('/green-journey/rules');
    return GreenRules(
      baselineGramsPerKm: _int(j['baselineGramsPerKm']),
      metroGramsPerKm: _int(j['metroGramsPerKm']),
      pointsPerKm: _int(j['pointsPerKm']),
      minTripMinutes: _int(j['minTripMinutes']),
      maxTripMinutes: _int(j['maxTripMinutes']),
      maxTripsPerDay: _int(j['maxCountedTripsPerDay']),
      pointsPerCheckIn: _int(j['pointsPerCheckIn']),
      maxDiscountVnd: _int(j['maxDiscountVnd']),
      // Backend cũ chưa trả các trường này: dùng mặc định (1000 điểm).
      minDiscountVnd: j['minDiscountVnd'] == null
          ? const GreenRules().minDiscountVnd
          : _int(j['minDiscountVnd']),
      redeemStep: j['redeemStepPoints'] == null
          ? const GreenRules().redeemStep
          : _int(j['redeemStepPoints']),
    );
  }
}
