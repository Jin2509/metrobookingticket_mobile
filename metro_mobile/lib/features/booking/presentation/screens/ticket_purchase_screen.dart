import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/booking/domain/entities/booking_request.dart';
import 'package:metro_mobile/features/booking/domain/entities/ticket_type.dart';
import 'package:metro_mobile/features/booking/presentation/controllers/booking_controllers.dart';
import 'package:metro_mobile/features/booking/presentation/controllers/purchase_controller.dart';
import 'package:metro_mobile/features/booking/presentation/widgets/purchase/cpoint_redeem_tile.dart';
import 'package:metro_mobile/features/booking/presentation/widgets/purchase/purchase_bar.dart';
import 'package:metro_mobile/features/booking/presentation/widgets/purchase/purchase_form.dart';
import 'package:metro_mobile/features/booking/presentation/widgets/purchase/start_purchase.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/student/student_providers.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// P29. Mua vé: chọn loại vé (+ ga nếu vé lượt) rồi sang thẳng mã QR.
class TicketPurchaseScreen extends ConsumerWidget {
  const TicketPurchaseScreen({required this.initial, super.key});

  final BookingRequest initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(purchaseProvider(initial));
    final table = ref.watch(fareTableProvider);
    final type = table.value?.types
        .where((t) => t.code == r.typeCode)
        .firstOrNull;
    final needsStations = type?.needsStations ?? false;
    final plan = needsStations
        ? ref.watch(routePlanProvider((r.fromId, r.toId))).value
        : null;
    final price = needsStations ? plan?.fare : type?.price;
    // Vé HSSV chưa được xác nhận thì khóa, thông báo nằm dưới danh sách vé.
    final student = ref.watch(studentVerificationProvider).value;
    final blocked =
        r.typeCode == studentTicketCode &&
        !(student?.isActive(clock.now()) ?? false);
    final points = ref.watch(useCpointProvider)
        ? ref.watch(redeemableCpointProvider(price))
        : 0;
    // Vé không theo chặng thì không gửi kèm ga.
    final request = BookingRequest(
      typeCode: r.typeCode,
      usePoints: points,
      fromId: needsStations ? r.fromId : null,
      toId: needsStations ? r.toId : null,
    );
    final form = ref.watch(bookingControllerProvider(request));
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.buyTicket),
        actions: [
          TextButton(
            onPressed: () => context.push(Routes.fares),
            child: Text(context.l10n.fares),
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CpointRedeemTile(price: price),
          PurchaseBar(
            price: price == null ? null : price - points,
            loading: form.submitting,
            error: form.error,
            onPay: price == null || blocked
                ? null
                : () => startPurchase(context, ref, request),
          ),
        ],
      ),
      body: AsyncValueView(
        value: table,
        onRetry: () => ref.invalidate(fareTableProvider),
        data: (t) => PurchaseForm(initial: initial, table: t, plan: plan),
      ),
    );
  }
}
