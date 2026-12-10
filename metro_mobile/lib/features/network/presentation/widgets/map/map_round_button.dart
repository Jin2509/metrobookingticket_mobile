import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/design_system.dart';

/// Nút tròn nổi trên bản đồ.
class MapRoundButton extends StatelessWidget {
  const MapRoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.selected = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  /// Màu biểu tượng, và màu nền khi [selected].
  final Color? color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? context.colors.onSurface;
    return Material(
      color: selected ? tint : context.metro.card,
      shape: const CircleBorder(),
      elevation: 3,
      shadowColor: MetroColors.shadow,
      child: IconButton(
        tooltip: tooltip,
        isSelected: selected,
        iconSize: 22,
        padding: const EdgeInsets.all(MetroSpacing.sm),
        icon: Icon(icon, color: selected ? Colors.white : tint),
        onPressed: onPressed,
      ),
    );
  }
}
