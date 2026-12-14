import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:metro_mobile/app/router/routes.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// `(01)(03)(19)` – số hiệu tuyến buýt, màu chủ đạo. Chạm một số tuyến để mở
/// giờ chạy, chuyến kế tiếp và trạm dừng của tuyến đó.
class BusRouteChips extends StatelessWidget {
  const BusRouteChips({required this.routes, super.key});

  final List<String> routes;

  @override
  Widget build(BuildContext context) {
    final bus = context.colors.primary;
    return Wrap(
      spacing: MetroSpacing.xxs,
      runSpacing: MetroSpacing.xxs,
      children: [
        for (final r in routes)
          Tooltip(
            message: context.l10n.busTapRouteHint,
            child: Material(
              color: bus.withValues(alpha: .15),
              borderRadius: MetroRadius.brPill,
              child: InkWell(
                borderRadius: MetroRadius.brPill,
                onTap: () => context.push(Routes.busRoute(r)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: Text(
                    r,
                    style: context.text.labelMedium?.copyWith(color: bus),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
