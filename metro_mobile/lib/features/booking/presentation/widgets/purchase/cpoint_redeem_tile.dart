import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metro_mobile/core/utils/money_formatter.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/green/domain/green_impact.dart';
import 'package:metro_mobile/features/green/presentation/controllers/green_controller.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Người dùng bật "Dùng CPoint" cho đơn đang mua.
final useCpointProvider = NotifierProvider.autoDispose<UseCpoint, bool>(
  UseCpoint.new,
);

class UseCpoint extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle({required bool on}) => state = on;
}

/// Số CPoint đơn giá [price] dùng được: theo số dư, giá vé và trần mỗi đơn.
final redeemableCpointProvider = Provider.autoDispose.family<int, int?>((
  ref,
  price,
) {
  if (price == null) return 0;
  final rules = ref.watch(greenRulesProvider).value ?? const GreenRules();
  return rules.redeemable(ref.watch(cpointBalanceProvider).value ?? 0, price);
});

/// Công tắc đổi CPoint thành tiền giảm, ngay trên nút thanh toán. Ẩn khi đơn
/// không dùng được điểm nào.
class CpointRedeemTile extends ConsumerWidget {
  const CpointRedeemTile({required this.price, super.key});

  final int? price;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final points = ref.watch(redeemableCpointProvider(price));
    if (points <= 0) return const SizedBox.shrink();
    final balance = ref.watch(cpointBalanceProvider).value ?? 0;
    return Material(
      color: context.metro.card,
      child: SwitchListTile(
        title: Text(l.useCpoint(count(balance))),
        subtitle: Text(l.useCpointSaving(money(points))),
        value: ref.watch(useCpointProvider),
        onChanged: (v) => ref.read(useCpointProvider.notifier).toggle(on: v),
      ),
    );
  }
}
