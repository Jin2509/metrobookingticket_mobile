import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/core/di/core_providers.dart';
import 'package:metro_mobile/core/network/api_exception.dart';
import 'package:metro_mobile/features/network/domain/entities/place.dart';

/// `GET /api/v1/places?q=`: địa điểm ở TP.HCM theo tên.
final placeSearchProvider = FutureProvider.autoDispose
    .family<List<Place>, String>((ref, query) async {
      // Chờ người dùng gõ xong mới gọi server.
      var cancelled = false;
      ref.onDispose(() => cancelled = true);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (cancelled) return const [];
      try {
        final res = await ref
            .read(dioProvider)
            .get<List<dynamic>>(
              '/api/v1/places',
              queryParameters: {'q': query},
            );
        return [
          for (final j in res.data ?? const <dynamic>[])
            Place(
              name: (j as Map<String, Object?>)['name']! as String,
              address: j['address'] as String? ?? '',
              lat: (j['latitude']! as num).toDouble(),
              lng: (j['longitude']! as num).toDouble(),
            ),
        ];
      } on DioException catch (e) {
        throw mapDioError(e);
      }
    });

/// Điểm đến đang xem trên bản đồ.
final destinationProvider = NotifierProvider<DestinationController, Place?>(
  DestinationController.new,
);

class DestinationController extends Notifier<Place?> {
  @override
  Place? build() => null;

  void set(Place place) => state = place;
  void clear() => state = null;
}
