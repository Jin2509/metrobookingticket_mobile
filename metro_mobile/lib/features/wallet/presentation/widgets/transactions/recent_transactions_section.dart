import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/wallet/presentation/controllers/wallet_controllers.dart';
import 'package:metro_mobile/features/wallet/presentation/widgets/transactions/transaction_tile.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Ba giao dịch mới nhất ở Trang chủ, "Xem tất cả" mở lịch sử (P52).
class RecentTransactionsSection extends ConsumerWidget {
  const RecentTransactionsSection({super.key});

  static const _count = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final transactions = ref.watch(transactionsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MetroSectionHeader(
          title: l.recentTransactions,
          actionLabel: l.viewAll,
          onAction: () => context.go(Routes.pTransactions),
        ),
        AsyncValueView(
          value: transactions,
          onRetry: () => ref.invalidate(transactionsProvider),
          data: (s) => s.items.isEmpty
              ? MetroCard(
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.receipt,
                        color: context.metro.mutedForeground,
                      ),
                      MetroSpacing.gapSm,
                      Text(l.noTransactions, style: context.text.bodyMedium),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, tx) in s.items.take(_count).indexed) ...[
                      if (i > 0) MetroSpacing.gapXs,
                      TransactionTile(tx: tx),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}
