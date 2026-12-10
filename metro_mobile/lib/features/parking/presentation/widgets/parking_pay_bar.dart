import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/core/utils/money_formatter.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/parking/domain/entities/parking_lot.dart';
import 'package:metro_mobile/features/parking/presentation/controllers/parking_form_controller.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Thanh dưới màn gửi xe: phí và nút Thanh toán. A3 hết chỗ, A4 còn lượt:
/// khóa nút và nói rõ lý do.
class ParkingPayBar extends ConsumerWidget {
  const ParkingPayBar({required this.lot, super.key});

  final ParkingLot lot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(parkingFormProvider);
    final full = lot.capacityOf(s.vehicle)?.isFull ?? true;
    final r = s.requestFor(lot.id);
    final preview = r == null
        ? null
        : ref.watch(parkingPreviewProvider(r)).value;
    final canPay = !full && preview != null && preview.activePassId == null;
    final reason = full ? l.errParkingFull : s.error;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.metro.card,
        boxShadow: const [BoxShadow(color: Color(0x12101B2B), blurRadius: 20)],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(MetroSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (reason != null) ...[
                Text(
                  reason,
                  style: context.text.bodySmall?.copyWith(
                    color: context.metro.destructive,
                  ),
                ),
                MetroSpacing.gapXs,
              ],
              Text(
                preview == null ? l.feeEmpty : l.fee(money(preview.fee)),
                style: context.text.titleMedium,
              ),
              MetroSpacing.gapXs,
              MetroButton(
                label: l.pay,
                size: MetroButtonSize.lg,
                expand: true,
                loading: s.submitting,
                onPressed: !canPay
                    ? null
                    : () async {
                        final id = await ref
                            .read(parkingFormProvider.notifier)
                            .pay(lot.id);
                        if (id != null && context.mounted) {
                          await context.push(Routes.payment(id));
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
