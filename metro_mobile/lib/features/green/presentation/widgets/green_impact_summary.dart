import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/core/utils/money_formatter.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/green/domain/green_impact.dart';
import 'package:metro_mobile/features/green/presentation/widgets/green_earth.dart';
import 'package:metro_mobile/features/green/presentation/widgets/green_format.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Nội dung thẻ CPoint trên nền xanh đậm.
class GreenImpactSummary extends StatelessWidget {
  const GreenImpactSummary({required this.summary, super.key});

  final GreenSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = summary;
    const white = MetroColors.primaryForeground;
    final small = context.text.labelMedium?.copyWith(color: white);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(child: Text(l.greenTitle, style: small)),
                      const Icon(
                        LucideIcons.chevronRight,
                        size: 16,
                        color: white,
                      ),
                    ],
                  ),
                  Text(
                    l.cpointAmount(count(s.cpoint)),
                    style: context.text.headlineMedium?.copyWith(
                      color: greenMint,
                    ),
                  ),
                  Text(greenTierLabel(l, s.tier), style: small),
                ],
              ),
            ),
            ExcludeSemantics(
              child: GreenEarth(size: 88, health: greenHealth(s.savedKg)),
            ),
          ],
        ),
        MetroSpacing.gapSm,
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: s.tier.progress(s.savedKg),
            minHeight: 8,
            borderRadius: MetroRadius.brPill,
            color: greenMint,
            backgroundColor: white.withValues(alpha: .18),
          ),
        ),
        MetroSpacing.gapXs,
        Text(greenFutuLine(l, s), style: small),
        if (s.trips > 0)
          Text(
            '${l.greenSavedKg(greenNumber(s.savedKg))} · '
            '${l.greenSummaryLine(s.trips, greenNumber(s.km))}',
            style: small,
          ),
      ],
    );
  }
}
