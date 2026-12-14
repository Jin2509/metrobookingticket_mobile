import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/bus/bus_providers.dart';
import 'package:metro_mobile/features/bus/domain/bus_entities.dart';
import 'package:metro_mobile/features/bus/presentation/widgets/bus_departure_row.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Danh sách tuyến sắp đến, chuyến gần nhất trước. Phút chờ tự cập nhật
/// theo đồng hồ, tuyến hết chuyến tự ẩn. Kéo xuống để tải lại.
class BusDeparturesList extends ConsumerWidget {
  const BusDeparturesList({
    required this.value,
    required this.onRefresh,
    required this.emptyText,
    super.key,
  });

  final AsyncValue<List<BusDeparture>> value;
  final Future<void> Function() onRefresh;
  final String emptyText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clock = ref.watch(busClockProvider).value ?? DateTime.now();
    final now = clock.hour * 60 + clock.minute;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: AsyncValueView(
        value: value,
        onRetry: onRefresh,
        data: (all) {
          final rows = [
            for (final d in all)
              if (d.times.where((t) => t >= now).firstOrNull case final n?)
                (d, n),
          ]..sort((a, b) => a.$2.compareTo(b.$2));
          if (rows.isEmpty) {
            return ListView(
              children: [EmptyState(icon: LucideIcons.bus, title: emptyText)],
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.only(bottom: MetroSpacing.fabClearance),
            itemCount: rows.length,
            separatorBuilder: (_, _) => Divider(
              height: 1,
              indent: MetroSpacing.md,
              endIndent: MetroSpacing.md,
              color: context.metro.border,
            ),
            itemBuilder: (_, i) => BusDepartureRow(
              departure: rows[i].$1,
              next: rows[i].$2,
              now: now,
              onTap: () => context.push(
                Routes.busRoute(
                  rows[i].$1.routeId,
                  stop: rows[i].$1.stopId,
                  outbound: rows[i].$1.outbound,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Tiêu đề khối (cỡ `titleMedium` như `MetroSectionHeader`): "Gần bạn" / "Quanh ga Ba Son".
class BusListHeader extends StatelessWidget {
  const BusListHeader({
    required this.icon,
    required this.title,
    this.onClose,
    super.key,
  });

  final IconData icon;
  final String title;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        MetroSpacing.md,
        MetroSpacing.xxs,
        MetroSpacing.xxs,
        MetroSpacing.xxs,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: context.colors.primary),
          MetroSpacing.gapXs,
          Expanded(child: Text(title, style: context.text.titleMedium)),
          if (onClose != null)
            IconButton(
              icon: const Icon(LucideIcons.x, size: 18),
              tooltip: context.l10n.busBackToNearMe,
              onPressed: onClose,
            ),
        ],
      ),
    );
  }
}
