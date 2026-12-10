import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/core/utils/money_formatter.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Thanh dưới màn mua vé: một nút `Thanh toán bằng QR · 12.000 ₫`. Ưu đãi
/// (nếu có) được backend trừ khi tạo đơn, số cuối cùng hiện trên mã QR.
class PurchaseBar extends StatelessWidget {
  const PurchaseBar({
    required this.price,
    required this.loading,
    required this.onPay,
    this.error,
    super.key,
  });

  final int? price;
  final bool loading;
  final VoidCallback? onPay;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final m = context.metro;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: m.card,
        border: Border(top: BorderSide(color: m.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(MetroSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: MetroSpacing.xs),
                  child: Text(
                    error!,
                    style: context.text.bodySmall?.copyWith(
                      color: m.destructive,
                    ),
                  ),
                ),
              MetroButton(
                label: price == null
                    ? context.l10n.pay
                    : context.l10n.payByQr(money(price!)),
                icon: LucideIcons.qrCode,
                size: MetroButtonSize.lg,
                expand: true,
                loading: loading,
                onPressed: onPay,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
