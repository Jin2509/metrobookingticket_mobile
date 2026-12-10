import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/features/booking/booking_providers.dart';
import 'package:metro_mobile/features/booking/presentation/controllers/booking_controllers.dart';
import 'package:metro_mobile/features/green/presentation/controllers/green_controller.dart';
import 'package:metro_mobile/features/network/network_providers.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/notifications/presentation/controllers/prefs_controller.dart';
import 'package:metro_mobile/features/parking/presentation/controllers/parking_form_controller.dart';
import 'package:metro_mobile/features/student/student_providers.dart';

/// Ga, tuyến, giá vé, bãi xe, chính sách có thể được đổi trên web: tải lại
/// khi quay về app và định kỳ khi đang mở.
class DataRefresher extends ConsumerStatefulWidget {
  const DataRefresher({required this.child, super.key});

  final Widget child;

  static const interval = Duration(minutes: 3);

  @override
  ConsumerState<DataRefresher> createState() => _DataRefresherState();
}

class _DataRefresherState extends ConsumerState<DataRefresher> {
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        unawaited(_refresh());
        _start();
      },
      onPause: () => _timer?.cancel(),
    );
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(
      DataRefresher.interval,
      (_) => unawaited(_refresh()),
    );
  }

  Future<void> _refresh() async {
    // Chỉ tải lại thứ đang được dùng, màn chưa mở thì tự tải khi vào.
    if (ref.exists(fareTableProvider)) {
      ref.read(bookingRepositoryProvider).clearCache();
      ref.invalidate(fareTableProvider);
    }
    ref
      ..invalidate(parkingLotsProvider)
      ..invalidate(newsProvider)
      ..invalidate(greenRulesProvider)
      ..invalidate(greenSummaryProvider)
      ..invalidate(cpointBalanceProvider)
      ..invalidate(studentVerificationProvider)
      ..invalidate(stationDetailProvider);
    if (!ref.exists(catalogProvider)) return;
    try {
      await ref.read(networkRepositoryProvider).getCatalog(refresh: true);
      if (mounted) ref.invalidate(catalogProvider);
    } on Object {
      // Mất mạng: giữ dữ liệu đang hiện, lần sau thử lại.
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
