import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/design_system/theme/metro_colors_ext.dart';
import 'package:metro_mobile/design_system/theme/metro_component_themes.dart';
import 'package:metro_mobile/design_system/theme/metro_text_theme.dart';
import 'package:metro_mobile/design_system/tokens/colors.dart';
import 'package:metro_mobile/design_system/tokens/radius.dart';
import 'package:metro_mobile/design_system/tokens/spacing.dart';
import 'package:metro_mobile/design_system/tokens/typography.dart';

/// Hai theme của app (mục 3), cùng tông navy tối: [light] (tên cũ, giữ để
/// không đổi chỗ gọi) cho Passenger với kiểu bo tròn thân thiện, staff cho
/// Staff Shell và màn Auth.
abstract final class MetroTheme {
  static final ThemeData light = _build(
    brightness: Brightness.dark,
    background: MetroColors.background,
    foreground: MetroColors.foreground,
    primary: MetroColors.primary,
    onPrimary: MetroColors.onPrimary,
    ext: MetroColorsExt.light,
  );

  static final ThemeData staff = _build(
    brightness: Brightness.dark,
    background: MetroColors.sidebar,
    foreground: MetroColors.sidebarForeground,
    primary: MetroColors.sidebarPrimary,
    onPrimary: MetroColors.sidebar,
    ext: MetroColorsExt.staff,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color foreground,
    required Color primary,
    required Color onPrimary,
    required MetroColorsExt ext,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: ext.secondary,
      onSecondary: foreground,
      tertiary: ext.accent,
      onTertiary: MetroColors.primaryForeground,
      error: ext.destructive,
      onError: MetroColors.primaryForeground,
      surface: ext.card,
      onSurface: foreground,
      onSurfaceVariant: ext.mutedForeground,
      surfaceContainerHighest: ext.muted,
      outline: ext.border,
      outlineVariant: ext.border,
    );
    // Ô nhập phân biệt bằng nền, chỉ hiện viền khi focus hoặc lỗi.
    const border = OutlineInputBorder(
      borderRadius: MetroRadius.brLg,
      borderSide: BorderSide.none,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: MetroTypography.fontFamily,
      scaffoldBackgroundColor: background,
      textTheme: metroTextTheme(foreground, ext.mutedForeground),
      extensions: [ext],
      dividerTheme: DividerThemeData(color: ext.border, thickness: 1),
      // Icon Lucide 24dp, nét đều.
      iconTheme: IconThemeData(size: 24, color: foreground),
      // Không dùng icon hệ thống: thay icon mặc định bằng Lucide.
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(LucideIcons.arrowLeft),
        closeButtonIconBuilder: (_) => const Icon(LucideIcons.x),
        drawerButtonIconBuilder: (_) => const Icon(LucideIcons.menu),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: foreground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: MetroTypography.title.copyWith(
          color: foreground,
          fontSize: 20,
        ),
      ),
      cardTheme: CardThemeData(
        color: ext.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: MetroRadius.brXl),
      ),
      // Hành khách: chip nền secondary; staff giữ nền muted như cũ.
      chipTheme: metroChipTheme(
        ext,
        foreground,
        primary,
        onPrimary,
        background: ext.friendly ? ext.secondary : ext.muted,
      ),
      segmentedButtonTheme: metroSegmentedTheme(ext, primary, onPrimary),
      tabBarTheme: metroTabBarTheme(ext, primary),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ext.muted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: MetroSpacing.md,
          vertical: 14,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: border.copyWith(
          borderSide: BorderSide(color: ext.destructive),
        ),
        hintStyle: MetroTypography.body.copyWith(color: ext.mutedForeground),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: ext.card,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(MetroRadius.xxl),
          ),
        ),
      ),
      // Vùng chạm tối thiểu 48dp (cả nút trên AppBar).
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, MetroSpacing.minTouch),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        // Hành khách: nền sáng hơn thẻ để chữ trắng đọc rõ.
        backgroundColor: ext.friendly ? ext.secondary : null,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: MetroRadius.brLg),
        contentTextStyle: MetroTypography.body.copyWith(
          color: MetroColors.primaryForeground,
        ),
      ),
    );
  }
}
