import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/features/network/presentation/controllers/map_panel_controller.dart';
import 'package:metro_mobile/features/network/presentation/controllers/place_providers.dart';

/// Chuyển sang tab Bản đồ. Đặt lựa chọn vào state trước vì tab giữ nguyên
/// màn hình, đổi tham số URL không đủ để chọn lại cùng một ga.
void openMap(BuildContext context, WidgetRef ref, {String? stationId}) {
  if (stationId != null) {
    ref.read(destinationProvider.notifier).clear();
    ref.read(mapPanelProvider.notifier).selectStation(stationId);
  }
  context.go(Routes.pMap);
}

/// Mở bản đồ để xem lộ trình tới điểm đến vừa chọn.
void openMapAtDestination(BuildContext context, WidgetRef ref) {
  ref.read(mapPanelProvider.notifier).clear();
  context.go(Routes.pMap);
}
