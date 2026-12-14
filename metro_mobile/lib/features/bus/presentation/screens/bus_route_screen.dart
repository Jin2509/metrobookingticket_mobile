import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/bus/bus_providers.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_route_body.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Chi tiết một tuyến buýt: giờ chạy, chuyến kế tiếp, bảng giờ, trạm dừng.
/// [route] là mã tuyến hoặc số tuyến hiển thị (VD "19").
class BusRouteScreen extends ConsumerWidget {
  const BusRouteScreen({
    required this.route,
    this.stopId,
    this.outbound,
    super.key,
  });

  final String route;

  /// Trạm đón và chiều xe, khi mở từ danh sách xe sắp đến.
  final String? stopId;
  final bool? outbound;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(busScheduleProvider(route));
    final code = schedule.value?.code ?? route;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.busRouteTitle(code))),
      body: AsyncValueView(
        value: schedule,
        onRetry: () => ref.invalidate(busScheduleProvider(route)),
        data: (s) =>
            BusRouteBody(schedule: s, stopId: stopId, outbound: outbound),
      ),
    );
  }
}
