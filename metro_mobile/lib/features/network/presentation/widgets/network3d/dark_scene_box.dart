import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/design_system.dart';

/// Ô nền tối chứa cảnh 3D, đặt trong khung sáng của app.
class DarkSceneBox extends StatelessWidget {
  const DarkSceneBox({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(MetroSpacing.sm),
      child: Theme(
        data: MetroTheme.staff,
        child: Material(
          color: MetroColors.sidebar,
          borderRadius: MetroRadius.brXxl,
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ),
    );
  }
}
