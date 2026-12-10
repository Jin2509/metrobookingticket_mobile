import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/green/domain/green_impact.dart';
import 'package:metro_mobile/features/green/presentation/controllers/green_controller.dart';
import 'package:metro_mobile/features/green/presentation/widgets/green_format.dart';
import 'package:metro_mobile/features/green/presentation/widgets/green_impact_summary.dart';

/// Thẻ "Hành trình xanh": CPoint, cấp, tiến độ và CO₂ đã bớt.
class GreenImpactCard extends ConsumerWidget {
  const GreenImpactCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s =
        ref.watch(greenSummaryProvider).value ??
        const GreenSummary(trips: 0, km: 0);
    return Semantics(
      button: true,
      child: ClipRRect(
        borderRadius: MetroRadius.brXl,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: greenSceneGradient(context, begin: Alignment.topLeft),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () => context.push(Routes.pGreen),
              child: Padding(
                padding: const EdgeInsets.all(MetroSpacing.md),
                child: GreenImpactSummary(summary: s),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
