import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/network/presentation/mappers/place_groups.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// Hàng biểu tượng nhóm tiện ích kèm số lượng. Chạm lại nhóm đang chọn thì
/// bỏ lọc. Chỉ hiện nhóm có dữ liệu.
class PlaceCategoryBar extends StatelessWidget {
  const PlaceCategoryBar({
    required this.places,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final List<NearbyPlace> places;
  final PlaceGroup? selected;
  final ValueChanged<PlaceGroup?> onSelect;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Category(
            icon: LucideIcons.layoutGrid,
            label: l.all,
            count: places.length,
            color: context.colors.primary,
            selected: selected == null,
            onTap: () => onSelect(null),
          ),
          for (final g in PlaceGroup.values)
            if (places.where((p) => p.group == g).length case final n
                when n > 0)
              _Category(
                icon: placeGroupIcon(g),
                label: placeGroupLabel(l, g),
                count: n,
                color: placeGroupColor(context, g),
                selected: selected == g,
                onTap: () => onSelect(selected == g ? null : g),
              ),
        ],
      ),
    );
  }
}

class _Category extends StatelessWidget {
  const _Category({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: MetroRadius.brLg,
        child: SizedBox(
          width: 72,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: MetroSpacing.xxs),
            child: Column(
              children: [
                Badge(
                  label: Text('$count'),
                  backgroundColor: context.metro.muted,
                  textColor: context.colors.onSurface,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: selected ? color : color.withValues(alpha: .12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 22,
                      color: selected ? Colors.white : color,
                    ),
                  ),
                ),
                MetroSpacing.gapXxs,
                Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
