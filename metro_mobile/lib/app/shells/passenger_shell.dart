import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/app/shells/passenger_nav_items.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/chatbot/presentation/widgets/chat_sheet.dart';
import 'package:metro_mobile/features/home/presentation/controllers/home_train_replay.dart';
import 'package:metro_mobile/l10n/gen/app_localizations.dart';

/// Scaffold + bottom nav 5 tab, giữ state từng tab (StatefulShellRoute).
/// Nút Trợ lý nổi chỉ hiện ở Trang chủ để không che nội dung và nút hành
/// động ở màn khác.
class PassengerShell extends ConsumerWidget {
  const PassengerShell({
    required this.shell,
    required this.location,
    super.key,
  });

  final StatefulNavigationShell shell;
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      floatingActionButton: location == Routes.pHome
          ? MascotFab(
              tooltip: l.assistantTitle,
              onPressed: () => ChatSheet.show(context),
            )
          : null,
      bottomNavigationBar: MetroBottomNav(
        items: passengerNavItems(l),
        currentIndex: shell.currentIndex,
        onTap: (i) {
          // Bấm tab Trang chủ (kể cả bấm lại): đoàn tàu trên ô tìm kiếm chạy.
          if (i == 0) ref.read(homeTrainReplayProvider.notifier).replay();
          shell.goBranch(i, initialLocation: i == shell.currentIndex);
        },
      ),
    );
  }
}
