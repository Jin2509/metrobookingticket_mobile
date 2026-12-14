import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/organisms/bottom_nav/metro_nav_item.dart';
import 'package:metro_mobile/design_system/theme/metro_colors_ext.dart';
import 'package:metro_mobile/design_system/tokens/radius.dart';
import 'package:metro_mobile/design_system/tokens/typography.dart';

/// Một nút tab: icon trong pill khi được chọn, nhãn, badge.
class MetroNavButton extends StatelessWidget {
  const MetroNavButton({
    required this.item,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final MetroNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final m = context.metro;
    final color = selected || item.prominent
        ? context.colors.primary
        : m.mutedForeground;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        highlightShape: BoxShape.rectangle,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (item.prominent)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: context.colors.primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: context.colors.primary.withValues(alpha: .35),
                      blurRadius: selected ? 12 : 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: SizedBox.square(
                  dimension: 40,
                  child: Icon(
                    item.icon,
                    size: 22,
                    color: context.colors.onPrimary,
                  ),
                ),
              )
            else
              Badge(
                isLabelVisible: item.badgeCount > 0,
                label: Text('${item.badgeCount}'),
                backgroundColor: m.destructive,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    // Hành khách: nền secondary bo tròn sau icon đang chọn.
                    color: !selected
                        ? null
                        : m.friendly
                        ? m.secondary
                        : color.withValues(alpha: .14),
                    borderRadius: MetroRadius.brPill,
                  ),
                  child: Icon(item.icon, size: 22, color: color),
                ),
              ),
            SizedBox(height: item.prominent ? 2 : 4),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: MetroTypography.label.copyWith(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
