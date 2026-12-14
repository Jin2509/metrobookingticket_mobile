import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/core/di/core_providers.dart';
import 'package:metro_mobile/core/permissions/location_consent.dart';
import 'package:metro_mobile/features/bus/data/bus_remote_source.dart';
import 'package:metro_mobile/features/bus/data/walk_route_source.dart';
import 'package:metro_mobile/features/bus/domain/bus_entities.dart';

final busSourceProvider = Provider<BusRemoteSource>(
  (ref) => BusRemoteSource(ref.watch(dioProvider)),
);

/// Lịch hôm nay của tuyến; nhận mã tuyến hoặc số tuyến hiển thị.
final busScheduleProvider = FutureProvider.autoDispose
    .family<BusSchedule, String>(
      (ref, route) => ref.watch(busSourceProvider).schedule(route),
    );

/// Trạm + đường đi theo chiều, để vẽ bản đồ và sơ đồ trạm.
final busGeoProvider = FutureProvider.autoDispose.family<BusRouteGeo, String>(
  (ref, route) => ref.watch(busSourceProvider).geo(route),
);

/// Bảng xe sắp đến quanh một ga.
final busDeparturesProvider = FutureProvider.autoDispose
    .family<List<BusDeparture>, String>(
      (ref, stationId) => ref.watch(busSourceProvider).departures(stationId),
    );

/// Vị trí GPS thật, cập nhật liên tục khi người dùng di chuyển (xin quyền
/// nếu cần); chỉ dùng trong phiên, không lưu.
final busLocationProvider = StreamProvider.autoDispose<LocationResult>(
  (ref) => ref.watch(locationServiceProvider).watch(),
);

/// Làm tròn ~50 m: đủ để danh sách/đường đi tự cập nhật khi đi bộ mà không
/// gọi lại API sau mỗi vài mét.
double busGridRound(double v) => (v * 2000).round() / 2000;

final walkRouteSourceProvider = Provider<WalkRouteSource>(
  (ref) => WalkRouteSource(),
);

/// Đường đi bộ thật từ vị trí (đã làm tròn) tới trạm đón.
final walkRouteProvider = FutureProvider.autoDispose
    .family<
      WalkRoute,
      ({double fromLat, double fromLng, double toLat, double toLng})
    >(
      (ref, p) => ref
          .watch(walkRouteSourceProvider)
          .route(p.fromLat, p.fromLng, p.toLat, p.toLng),
    );

/// Xe sắp đến quanh vị trí người dùng (đã được cấp quyền).
final busNearMeProvider = FutureProvider.autoDispose
    .family<List<BusDeparture>, ({double lat, double lng})>(
      (ref, p) => ref.watch(busSourceProvider).departuresNear(p.lat, p.lng),
    );

/// Đồng hồ phút, để "chuyến kế tiếp" tự cập nhật khi màn đang mở.
final busClockProvider = StreamProvider.autoDispose<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream.periodic(const Duration(seconds: 30), (_) => DateTime.now());
});
