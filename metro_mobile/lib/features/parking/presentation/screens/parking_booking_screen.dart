import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/parking/domain/entities/parking_lot.dart';
import 'package:metro_mobile/features/parking/presentation/controllers/parking_form_controller.dart';
import 'package:metro_mobile/features/parking/presentation/widgets/parking_pay_bar.dart';
import 'package:metro_mobile/features/parking/presentation/widgets/parking_step_details.dart';
import 'package:metro_mobile/features/parking/presentation/widgets/parking_step_lot.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// P35. Đặt chỗ gửi xe trên một màn (UC10-01): chọn bãi, nhập biển số và gói,
/// phí hiện ở thanh dưới, bấm là sang QR thanh toán.
class ParkingBookingScreen extends ConsumerWidget {
  const ParkingBookingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lots = ref.watch(parkingLotsProvider);
    final list = lots.value ?? const <ParkingLot>[];
    final id = ref.watch(parkingFormProvider.select((s) => s.lotId));
    ParkingLot pick(List<ParkingLot> all) =>
        all.where((l) => l.id == id).firstOrNull ?? all.first;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.parkingBookTitle)),
      bottomNavigationBar: list.isEmpty ? null : ParkingPayBar(lot: pick(list)),
      body: AsyncValueView(
        value: lots,
        onRetry: () => ref.invalidate(parkingLotsProvider),
        data: (all) => ListView(
          padding: const EdgeInsets.all(MetroSpacing.md),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            ParkingStepLot(lots: all, lot: pick(all)),
            MetroSpacing.gapMd,
            ParkingStepDetails(lot: pick(all)),
          ],
        ),
      ),
    );
  }
}
