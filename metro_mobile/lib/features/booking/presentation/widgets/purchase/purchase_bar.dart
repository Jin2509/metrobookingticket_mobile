import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/core/utils/money_formatter.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Thanh dưới màn chọn vé (P29): `Tạm tính 12.000 ₫  [ Tiếp tục ]`. Ưu đãi
/// và CPoint được chọn ở bước thanh toán.
class PurchaseBar extends StatelessWidget {
  const PurchaseBar({required this.price, required this.onContinue, super.key});

  final int? price;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final m = context.metro;
    final l = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: m.card,
        border: Border(top: BorderSide(color: m.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(MetroSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.subtotal, style: context.text.bodySmall),
                    Text(
                      price == null ? '—' : money(price!),
                      style: context.text.titleMedium,
                    ),
                  ],
                ),
              ),
              MetroButton(
                label: l.continueAction,
                icon: LucideIcons.arrowRight,
                size: MetroButtonSize.lg,
                onPressed: onContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
