import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/wallet/presentation/widgets/my_tickets/parking_passes_tab.dart';
import 'package:metro_mobile/features/wallet/presentation/widgets/my_tickets/tickets_tab.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// P40. Vé của tôi: vé và lượt gửi xe còn hiệu lực. Vé cũ ở Lịch sử đặt.
class MyTicketsScreen extends StatelessWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: _Bar(),
        body: TabBarView(children: [TicketsTab(), ParkingPassesTab()]),
      ),
    );
  }
}

class _Bar extends StatelessWidget implements PreferredSizeWidget {
  const _Bar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 48);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(context.l10n.myTickets),
      actions: [
        IconButton(
          tooltip: context.l10n.bookingHistory,
          icon: const Icon(LucideIcons.history),
          onPressed: () => context.push(Routes.bookingHistory),
        ),
        IconButton(
          tooltip: context.l10n.menuTransactions,
          icon: const Icon(LucideIcons.receipt),
          onPressed: () => context.go(Routes.pTransactions),
        ),
        TextButton.icon(
          onPressed: () => context.push(Routes.buy()),
          icon: const Icon(LucideIcons.ticketPlus, size: 18),
          label: Text(context.l10n.buyTicket),
        ),
        MetroSpacing.gapXs,
      ],
      bottom: TabBar(
        tabs: [
          Tab(text: context.l10n.trainTickets),
          Tab(text: context.l10n.navParking),
        ],
      ),
    );
  }
}
