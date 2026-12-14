import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/theme/metro_colors_ext.dart';

enum MetroButtonVariant { primary, secondary, outline, ghost, destructive }

enum MetroButtonSize {
  sm(40, 40, 14, 15),
  md(48, 52, 20, 16),
  lg(56, 52, 24, 17);

  MetroButtonSize(
    this.height,
    this.friendlyHeight,
    this.paddingX,
    this.fontSize,
  );

  /// Chiều cao ở theme staff.
  final double height;

  /// Chiều cao ở kiểu hành khách (`friendly`): nút chính cao 52dp.
  final double friendlyHeight;
  final double paddingX;
  final double fontSize;
}

/// Màu nền / chữ / viền theo variant, giống `ui/button.tsx` trên web.
({Color bg, Color fg, Color? border}) resolveButtonColors(
  BuildContext context,
  MetroButtonVariant variant,
) {
  final c = context.colors;
  final m = context.metro;
  return switch (variant) {
    MetroButtonVariant.primary => (
      bg: c.primary,
      fg: c.onPrimary,
      border: null,
    ),
    MetroButtonVariant.secondary => (
      bg: m.secondary,
      fg: c.onSurface,
      border: null,
    ),
    MetroButtonVariant.outline => (bg: m.muted, fg: c.onSurface, border: null),
    MetroButtonVariant.ghost => (
      bg: Colors.transparent,
      fg: c.primary,
      border: null,
    ),
    MetroButtonVariant.destructive => (
      bg: m.destructive,
      fg: c.onError,
      border: null,
    ),
  };
}
