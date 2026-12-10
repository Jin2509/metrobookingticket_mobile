import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/app/shells/passenger_nav_items.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/chatbot/presentation/widgets/chat_sheet.dart';
import 'package:metro_mobile/l10n/gen/app_localizations.dart';

/// Scaffold + bottom nav 5 tab, giữ state từng tab (StatefulShellRoute).
/// Nút Trợ lý nổi chỉ hiện ở Trang chủ để không che nội dung và nút hành
/// động ở màn khác.
class PassengerShell extends StatelessWidget {
  const PassengerShell({
    required this.shell,
    required this.location,
    super.key,
  });

  final StatefulNavigationShell shell;
  final String location;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      floatingActionButton: location == Routes.pHome
          ? FloatingActionButton(
              heroTag: 'assistant',
              tooltip: l.assistantTitle,
              onPressed: () => ChatSheet.show(context),
              backgroundColor: context.metro.card,
              child: const IgnorePointer(child: MetroMascot(size: 44)),
            )
          : null,
      bottomNavigationBar: MetroBottomNav(
        items: passengerNavItems(l),
        currentIndex: shell.currentIndex,
        onTap: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
      ),
    );
  }
}
