import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/core/di/core_providers.dart';
import 'package:metro_mobile/core/utils/date_formatter.dart';
import 'package:metro_mobile/features/forecast/data/sources/forecast_fallback_source.dart';
import 'package:metro_mobile/features/forecast/data/sources/forecast_remote_source.dart';
import 'package:metro_mobile/features/forecast/data/sources/forecast_rule_source.dart';
import 'package:metro_mobile/features/forecast/domain/entities/station_forecast.dart';
import 'package:metro_mobile/features/forecast/domain/repositories/forecast_repository.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';

final forecastRepositoryProvider = Provider<ForecastRepository>(
  (ref) => ForecastFallbackSource(
    ForecastRemoteSource(ref.watch(dioProvider)),
    ForecastRuleSource(() => ref.read(catalogProvider.future)),
  ),
);

/// Giờ hiện tại theo múi giờ Việt Nam, dùng cho mọi phép so sánh giờ đông.
DateTime forecastNow() => toVnTime(clock.now());

final stationForecastProvider = FutureProvider.autoDispose
    .family<StationForecast, String>(
      (ref, stationId) => ref
          .watch(forecastRepositoryProvider)
          .getStationForecast(stationId, forecastNow()),
    );

final networkCrowdProvider =
    FutureProvider.autoDispose<Map<String, ForecastLevel>>(
      (ref) =>
          ref.watch(forecastRepositoryProvider).getNetworkCrowd(forecastNow()),
    );
