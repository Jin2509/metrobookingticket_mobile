import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/home/presentation/controllers/quick_book_controller.dart';
import 'package:metro_mobile/features/network/presentation/controllers/catalog_providers.dart';
import 'package:metro_mobile/features/network/presentation/navigation/open_map.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Năm việc chính xếp một hàng, icon đặt trong ô tròn nền secondary: Mua vé,
/// Gửi xe, Bản đồ, Xe buýt, Tuyến.
class HomeQuickActions extends ConsumerWidget {
  const HomeQuickActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final picked = ref.watch(quickBookProvider.select((s) => s.fromId));
    final catalog = ref.watch(catalogProvider).value;
    final from = picked != null && catalog?.station(picked) != null
        ? picked
        : null;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, action) in [
          _ActionTile(
            icon: LucideIcons.ticket,
            label: l.buyTicket,
            onTap: () => context.push(Routes.buy(from: from)),
          ),
          _ActionTile(
            icon: LucideIcons.squareParking,
            label: l.navParking,
            onTap: () => context.push(Routes.pParkingBook),
          ),
          _ActionTile(
            icon: LucideIcons.map,
            label: l.map,
            onTap: () => openMap(context, ref, stationId: from),
          ),
          _ActionTile(
            icon: LucideIcons.bus,
            label: l.busTitle,
            onTap: () => context.push(Routes.pExploreBus),
          ),
          _ActionTile(
            icon: LucideIcons.waypoints,
            label: l.lineDiagram,
            onTap: () => context.push(Routes.pExploreNetwork),
          ),
        ].indexed) ...[if (i > 0) MetroSpacing.gapXs, Expanded(child: action)],
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: MetroRadius.brLg,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: MetroSpacing.xxs),
          child: Column(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: context.metro.secondary,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: 56,
                  child: Icon(icon, size: 24, color: context.colors.primary),
                ),
              ),
              MetroSpacing.gapXs,
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: context.text.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
