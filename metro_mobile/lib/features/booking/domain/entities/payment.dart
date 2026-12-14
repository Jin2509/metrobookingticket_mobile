import 'package:flutter/foundation.dart';

enum PaymentStatus {
  pending,
  success,
  failed,
  expired,
  cancelled,

  /// A4: đã trừ tiền nhưng tạo vé lỗi → đang hoàn tiền.
  refundPending;

  bool get isTerminal => this != PaymentStatus.pending;

  static PaymentStatus parse(String? v) => switch (v) {
    'SUCCESS' => success,
    'FAILED' => failed,
    'EXPIRED' => expired,
    'CANCELLED' => cancelled,
    'REFUND_PENDING' => refundPending,
    _ => pending,
  };
}

/// Đơn thanh toán có hiệu lực 10 phút (mục 10.2): trang VNPay
/// ([paymentUrl]) hoặc mã VietQR (SePay).
@immutable
class PaymentSession {
  const PaymentSession({
    required this.orderId,
    required this.orderCode,
    required this.amount,
    required this.qrContent,
    required this.expiresAt,
    this.qrImageUrl,
    this.paymentUrl,
  });

  final String orderId;
  final String orderCode;
  final int amount;

  /// Chuỗi VietQR (SePay) để vẽ mã QR.
  final String qrContent;
  final DateTime expiresAt;

  /// Ảnh QR do SePay vẽ; dùng khi app không tự dựng được [qrContent].
  final String? qrImageUrl;

  /// Link trang thanh toán VNPay (đã ký); có thì mở trình duyệt thay vì
  /// hiện QR. Null khi đơn không còn chờ.
  final String? paymentUrl;

  bool get isVnpay => paymentUrl != null && paymentUrl!.isNotEmpty;
}

/// Kết quả bấm "Thanh toán": hiện QR chờ chuyển khoản, hoặc vé đã được cấp
/// ngay (vé 0đ nhờ ưu đãi/điểm).
sealed class PaymentStart {
  const PaymentStart();
}

class QrPayment extends PaymentStart {
  const QrPayment(this.session);
  final PaymentSession session;
}

class PaidNow extends PaymentStart {
  const PaidNow({this.ticketId});
  final String? ticketId;
}

/// Gói tin `/user/queue/payments` hoặc kết quả poll.
@immutable
class PaymentUpdate {
  const PaymentUpdate({
    required this.orderId,
    required this.status,
    this.ticketId,
    this.parkingId,
    this.refundCode,
  });

  final String orderId;
  final PaymentStatus status;

  /// Có khi SUCCESS: mở QR vé ngay.
  final String? ticketId;

  /// Có khi đơn gửi xe SUCCESS: mở QR gửi xe.
  final String? parkingId;

  /// Mã tra soát khi đang hoàn tiền (A4).
  final String? refundCode;
}
