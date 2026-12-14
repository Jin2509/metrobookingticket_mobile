import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/booking/domain/entities/booking_request.dart';
import 'package:metro_mobile/features/booking/presentation/controllers/booking_controllers.dart';
import 'package:metro_mobile/features/booking/presentation/widgets/booking_confirm/fare_breakdown.dart';
import 'package:metro_mobile/features/booking/presentation/widgets/booking_confirm/pay_button_bar.dart';
import 'package:metro_mobile/features/booking/presentation/widgets/booking_confirm/payment_method_card.dart';
import 'package:metro_mobile/features/booking/presentation/widgets/booking_confirm/trip_header.dart';
import 'package:metro_mobile/features/booking/presentation/widgets/purchase/booking_steps.dart';
import 'package:metro_mobile/features/booking/presentation/widgets/purchase/cpoint_redeem_tile.dart';
import 'package:metro_mobile/features/booking/presentation/widgets/purchase/start_purchase.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// P30. Thanh toán – bước 2/3: xem giá, tích dùng CPoint, chọn phương thức
/// rồi mới tạo mã QR (P32).
class BookingConfirmScreen extends ConsumerWidget {
  const BookingConfirmScreen({required this.request, super.key});

  /// Loại vé + ga từ bước 1, chưa có số CPoint.
  final BookingRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final preview = ref.watch(orderPreviewProvider(request));
    final subtotal = preview.value?.total;
    final points = ref.watch(appliedCpointProvider(subtotal));
    final order = BookingRequest(
      typeCode: request.typeCode,
      fromId: request.fromId,
      toId: request.toId,
      usePoints: points,
    );
    final form = ref.watch(bookingControllerProvider(order));
    return Scaffold(
      appBar: AppBar(title: Text(l.bookingConfirmTitle)),
      bottomNavigationBar: subtotal == null
          ? null
          : PayButtonBar(
              total: subtotal - points,
              loading: form.submitting,
              error: form.error,
              onPay: () => startPurchase(context, ref, order),
            ),
      body: AsyncValueView(
        value: preview,
        onRetry: () => ref.invalidate(orderPreviewProvider(request)),
        data: (p) => ListView(
          padding: const EdgeInsets.all(MetroSpacing.md),
          children: [
            const BookingSteps(current: 1),
            MetroSpacing.gapMd,
            TripHeader(preview: p),
            MetroSpacing.gapMd,
            CpointRedeemTile(price: p.total),
            MetroSpacing.gapMd,
            FareBreakdown(preview: p, cpoint: points),
            MetroSpacing.gapMd,
            const PaymentMethodCard(),
          ],
        ),
      ),
    );
  }
}
