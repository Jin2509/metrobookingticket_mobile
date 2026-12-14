import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/core/utils/money_formatter.dart';
import 'package:metro_mobile/design_system/atoms/metro_button.dart';
import 'package:metro_mobile/design_system/molecules/countdown_chip.dart';
import 'package:metro_mobile/design_system/molecules/metro_card.dart';
import 'package:metro_mobile/design_system/organisms/payment_qr/payment_qr_parts.dart';
import 'package:metro_mobile/design_system/theme/metro_colors_ext.dart';
import 'package:metro_mobile/design_system/tokens/spacing.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Thanh toán qua cổng VNPay: số tiền, mã đơn, đếm ngược, nút mở trang
/// VNPay ([onOpen]), trạng thái chờ, nút hủy. Chỉ nhận props.
class PaymentGatewaySheet extends StatelessWidget {
  const PaymentGatewaySheet({
    required this.amount,
    required this.orderCode,
    required this.timeLeft,
    required this.expired,
    required this.onExpired,
    required this.onRenew,
    required this.onOpen,
    required this.onCancel,
    this.cancelling = false,
    super.key,
  });

  final int amount;
  final String orderCode;
  final Duration timeLeft;
  final bool expired;
  final VoidCallback onExpired;
  final VoidCallback onRenew;
  final VoidCallback onOpen;
  final VoidCallback onCancel;
  final bool cancelling;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final muted = context.text.bodySmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MetroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(l.vnpayTitle, style: context.text.titleSmall),
                  ),
                  if (expired)
                    Text(l.codeExpired, style: muted)
                  else
                    CountdownChip(
                      key: ValueKey(orderCode + timeLeft.inSeconds.toString()),
                      duration: timeLeft,
                      onExpired: onExpired,
                    ),
                ],
              ),
              MetroSpacing.gapSm,
              Text(l.vnpayHint, style: muted),
              MetroSpacing.gapSm,
              PaymentInfoRow(
                label: l.amount,
                value: money(amount),
                strong: true,
              ),
              PaymentInfoRow(label: l.orderCode, value: orderCode),
            ],
          ),
        ),
        MetroSpacing.gapMd,
        if (expired)
          MetroButton(
            label: l.newCode,
            icon: LucideIcons.refreshCw,
            expand: true,
            onPressed: onRenew,
          )
        else ...[
          MetroButton(
            label: l.vnpayOpen,
            icon: LucideIcons.creditCard,
            expand: true,
            onPressed: onOpen,
          ),
          MetroSpacing.gapMd,
          const PaymentWaiting(),
        ],
        MetroSpacing.gapMd,
        MetroButton(
          label: l.cancelTransaction,
          variant: MetroButtonVariant.outline,
          expand: true,
          loading: cancelling,
          onPressed: onCancel,
        ),
      ],
    );
  }
}
