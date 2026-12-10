import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/features/booking/domain/entities/booking_request.dart';
import 'package:metro_mobile/features/booking/domain/entities/payment.dart';
import 'package:metro_mobile/features/booking/presentation/controllers/booking_controllers.dart';
import 'package:metro_mobile/features/green/presentation/controllers/green_controller.dart';

/// Tạo đơn mua vé rồi sang màn QR, hoặc màn kết quả nếu vé 0đ.
Future<void> startPurchase(
  BuildContext context,
  WidgetRef ref,
  BookingRequest request,
) async {
  final start = await ref
      .read(bookingControllerProvider(request).notifier)
      .pay();
  if (!context.mounted) return;
  if (start != null) {
    // Điểm vừa bị trừ: tải lại số dư.
    ref
      ..invalidate(cpointBalanceProvider)
      ..invalidate(greenSummaryProvider);
  }
  switch (start) {
    // `push`: hủy ở màn QR thì quay lại đúng lựa chọn đang có.
    case QrPayment(:final session):
      await context.push(Routes.payment(session.orderId));
    // Vé 0đ được cấp ngay: bỏ qua màn QR.
    case PaidNow(:final ticketId):
      context.pushReplacement(
        Routes.paymentResult(
          ticketId ?? '',
          PaymentStatus.success.name,
          ticketId: ticketId,
        ),
      );
    case null:
      break;
  }
}
