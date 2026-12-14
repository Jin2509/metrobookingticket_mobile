import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/booking/domain/entities/order_preview.dart';
import 'package:metro_mobile/features/booking/presentation/widgets/booking_confirm/discount_row.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Giá vé, ưu đãi, phần trừ bằng CPoint và số tiền phải trả (P30).
class FareBreakdown extends StatelessWidget {
  const FareBreakdown({required this.preview, required this.cpoint, super.key});

  final OrderPreview preview;

  /// Số CPoint đã tích dùng cho đơn (1 điểm = 1 đồng).
  final int cpoint;

  @override
  Widget build(BuildContext context) {
    final p = preview;
    final l = context.l10n;
    return MetroCard(
      child: Column(
        children: [
          DiscountRow(label: l.fare, amount: p.basePrice),
          for (final d in p.discounts)
            DiscountRow(label: d.label, amount: d.amount, negative: true),
          if (cpoint > 0)
            DiscountRow(
              label: l.cpointDiscount,
              amount: cpoint,
              negative: true,
            ),
          const Divider(height: MetroSpacing.lg),
          DiscountRow(label: l.pay, amount: p.total - cpoint, strong: true),
        ],
      ),
    );
  }
}
