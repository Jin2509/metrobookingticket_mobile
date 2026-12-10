import 'package:metro_mobile/core/error/failure.dart';
import 'package:metro_mobile/features/forecast/domain/entities/station_forecast.dart';
import 'package:metro_mobile/features/forecast/domain/repositories/forecast_repository.dart';

/// Ưu tiên số liệu của server, lỗi hoặc chưa có thì dùng ước tính.
class ForecastFallbackSource implements ForecastRepository {
  const ForecastFallbackSource(this._primary, this._backup);
  final ForecastRepository _primary;
  final ForecastRepository _backup;

  @override
  Future<StationForecast> getStationForecast(
    String stationId,
    DateTime at,
  ) async {
    try {
      return await _primary.getStationForecast(stationId, at);
    } on Failure {
      return await _backup.getStationForecast(stationId, at);
    }
  }

  @override
  Future<Map<String, ForecastLevel>> getNetworkCrowd(DateTime at) async {
    try {
      return await _primary.getNetworkCrowd(at);
    } on Failure {
      return await _backup.getNetworkCrowd(at);
    }
  }
}
