import 'package:metro_mobile/features/forecast/domain/entities/station_forecast.dart';
import 'package:metro_mobile/features/forecast/domain/repositories/forecast_repository.dart';
import 'package:metro_mobile/features/network/domain/entities/network_catalog.dart';

/// Ước tính theo khung giờ đi làm, đi học (không phải số đo). Ga đầu cuối và
/// ga trung chuyển đông hơn. Dùng khi server chưa có số liệu.
class ForecastRuleSource implements ForecastRepository {
  const ForecastRuleSource(this._catalog);
  final Future<NetworkCatalog> Function() _catalog;

  static bool _weekend(DateTime at) => at.weekday >= DateTime.saturday;

  static bool _busy(NetworkCatalog c, String id) =>
      (c.station(id)?.isInterchange ?? false) ||
      c.lines.any(
        (l) =>
            l.stationIds.isNotEmpty &&
            (l.stationIds.first == id || l.stationIds.last == id),
      );

  static ForecastLevel crowdAt(int hour, DateTime at, {required bool busy}) {
    final (peak, medium) = _weekend(at)
        ? (const {17, 18}, const {9, 10, 11, 15, 16, 19, 20})
        : (const {7, 8, 17, 18}, const {6, 9, 11, 12, 16, 19});
    if (peak.contains(hour)) return ForecastLevel.high;
    if (!medium.contains(hour)) return ForecastLevel.low;
    return busy && (hour == 16 || hour == 19)
        ? ForecastLevel.high
        : ForecastLevel.medium;
  }

  static ForecastLevel roadAt(DateTime at) {
    final h = at.hour;
    if (!_weekend(at) && const {7, 8, 16, 17, 18}.contains(h)) {
      return ForecastLevel.high;
    }
    return h >= 6 && h <= 21 ? ForecastLevel.medium : ForecastLevel.low;
  }

  @override
  Future<StationForecast> getStationForecast(
    String stationId,
    DateTime at,
  ) async {
    final busy = _busy(await _catalog(), stationId);
    final crowd = {for (var h = 5; h <= 22; h++) h: crowdAt(h, at, busy: busy)};
    return StationForecast(
      stationId: stationId,
      source: 'RULE',
      crowdByHour: crowd,
      road: roadAt(at),
      peaks: peaksOf(crowd),
    );
  }

  @override
  Future<Map<String, ForecastLevel>> getNetworkCrowd(DateTime at) async {
    final c = await _catalog();
    return {
      for (final id in c.stations.keys)
        id: crowdAt(at.hour, at, busy: _busy(c, id)),
    };
  }
}
