import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/core/utils/money_formatter.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/green/domain/green_impact.dart';
import 'package:metro_mobile/features/green/presentation/controllers/green_controller.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Người dùng tích "Dùng CPoint" cho đơn đang thanh toán.
final useCpointProvider = NotifierProvider.autoDispose<UseCpoint, bool>(
  UseCpoint.new,
);

class UseCpoint extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle({required bool on}) => state = on;
}

/// Số CPoint đơn giá `price` dùng được (bội 1000): theo số dư, giá vé, trần và
/// mức giảm tối thiểu (dưới mức đó thì 0).
final redeemableCpointProvider = Provider.autoDispose.family<int, int?>((
  ref,
  price,
) {
  if (price == null) return 0;
  final rules = ref.watch(greenRulesProvider).value ?? const GreenRules();
  return rules.redeemable(ref.watch(cpointBalanceProvider).value ?? 0, price);
});

/// Số CPoint thực sự trừ vào đơn giá `price`: 0 khi chưa tích ô.
final appliedCpointProvider = Provider.autoDispose.family<int, int?>(
  (ref, price) => ref.watch(useCpointProvider)
      ? ref.watch(redeemableCpointProvider(price))
      : 0,
);

/// Ô tích "Dùng CPoint" ở bước thanh toán (P30). Không có điểm thì ẩn; có
/// điểm nhưng không đủ mức giảm tối thiểu thì khóa và nói rõ lý do.
class CpointRedeemTile extends ConsumerWidget {
  const CpointRedeemTile({required this.price, super.key});

  final int? price;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final balance = ref.watch(cpointBalanceProvider).value ?? 0;
    if (balance <= 0) return const SizedBox.shrink();
    final rules = ref.watch(greenRulesProvider).value ?? const GreenRules();
    final points = ref.watch(redeemableCpointProvider(price));
    final usable = points > 0;
    return MetroCard(
      padding: EdgeInsets.zero,
      child: CheckboxListTile(
        controlAffinity: ListTileControlAffinity.leading,
        shape: const RoundedRectangleBorder(borderRadius: MetroRadius.brLg),
        title: Text(l.useCpoint(count(balance))),
        subtitle: Text(
          usable
              ? l.useCpointSaving(money(points))
              : l.cpointBelowMin(count(rules.minDiscountVnd)),
        ),
        value: usable && ref.watch(useCpointProvider),
        onChanged: usable
            ? (v) => ref.read(useCpointProvider.notifier).toggle(on: v ?? false)
            : null,
      ),
    );
  }
}
