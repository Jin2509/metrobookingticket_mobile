import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/booking/presentation/controllers/payment_controller.dart';
import 'package:metro_mobile/l10n/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

/// Ghép controller với `PaymentGatewaySheet` (đơn VNPay: mở trang thanh toán
/// trong trình duyệt) hoặc `PaymentQrSheet` (đơn SePay: mã VietQR). Đếm
/// ngược, tạo đơn mới, hủy; app vẫn poll trạng thái đơn trong lúc khách
/// thanh toán bên ngoài. Không hiển thị thông tin tài khoản nhận.
class PaymentQrBody extends ConsumerWidget {
  const PaymentQrBody({required this.orderId, super.key});

  final String orderId;

  static Future<void> confirmCancel(
    BuildContext context,
    WidgetRef ref,
    String orderId,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.cancelTransactionTitle),
        content: Text(ctx.l10n.cancelTransactionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.continuePayment),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.cancelTransaction),
          ),
        ],
      ),
    );
    if (!(ok ?? false) || !context.mounted) return;
    final error = await ref
        .read(paymentControllerProvider(orderId).notifier)
        .cancel();
    if (!context.mounted) return;
    if (error != null) {
      MascotToast.of(context)(error, mood: MascotMood.worried);
      return;
    }
    context.canPop() ? context.pop() : context.go(Routes.pHome);
  }

  static Future<void> openGateway(BuildContext context, String url) async {
    final failed = context.l10n.vnpayOpenFailed;
    final toast = MascotToast.of(context);
    var ok = false;
    try {
      ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } on Object {
      ok = false;
    }
    if (!ok) toast(failed, mood: MascotMood.worried);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(paymentControllerProvider(orderId));
    final ctrl = ref.read(paymentControllerProvider(orderId).notifier);
    final session = state.session;
    if (state.error != null) {
      return ErrorState(
        message: state.error!,
        onRetry: () => context.go(Routes.pHome),
      );
    }
    if (session == null) {
      return const Center(child: MetroSkeleton(width: 252, height: 252));
    }
    final left = session.expiresAt.difference(DateTime.now().toUtc());
    return ListView(
      padding: const EdgeInsets.all(MetroSpacing.md),
      children: [
        if (session.isVnpay)
          PaymentGatewaySheet(
            amount: session.amount,
            orderCode: session.orderCode,
            timeLeft: left.isNegative ? Duration.zero : left,
            expired: state.expired || left.isNegative,
            cancelling: state.cancelling,
            onExpired: ctrl.expire,
            onRenew: ctrl.renew,
            onOpen: () => openGateway(context, session.paymentUrl!),
            onCancel: () => confirmCancel(context, ref, orderId),
          )
        else
          PaymentQrSheet(
            qrData: session.qrContent,
            qrImageUrl: session.qrImageUrl,
            amount: session.amount,
            orderCode: session.orderCode,
            timeLeft: left.isNegative ? Duration.zero : left,
            expired: state.expired || left.isNegative,
            cancelling: state.cancelling,
            onExpired: ctrl.expire,
            onRenew: ctrl.renew,
            onCancel: () => confirmCancel(context, ref, orderId),
          ),
      ],
    );
  }
}
