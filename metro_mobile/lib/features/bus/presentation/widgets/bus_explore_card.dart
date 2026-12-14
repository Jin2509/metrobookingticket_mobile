import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Thẻ "Tra cứu xe buýt" ở tab Khám phá, mở danh sách tuyến buýt.
class BusExploreCard extends StatelessWidget {
  const BusExploreCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bus = context.colors.primary;
    return MetroCard(
      onTap: () => context.push(Routes.pExploreBus),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: bus.withValues(alpha: .14),
              borderRadius: MetroRadius.brLg,
            ),
            child: SizedBox.square(
              dimension: 52,
              child: Icon(LucideIcons.busFront, color: bus, size: 26),
            ),
          ),
          MetroSpacing.gapSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.busExploreCta, style: context.text.titleMedium),
                MetroSpacing.gapXxs,
                Text(l.busExploreCtaBody, style: context.text.bodySmall),
              ],
            ),
          ),
          Icon(LucideIcons.chevronRight, color: context.metro.mutedForeground),
        ],
      ),
    );
  }
}
