import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/design_system.dart';

/// Ô số tuyến buýt (VD "19"): cùng cỡ ô icon của danh sách trong app (40),
/// nền nhạt, chữ nhãn màu chủ đạo.
class BusRouteBadge extends StatelessWidget {
  const BusRouteBadge({required this.code, super.key});

  final String code;

  @override
  Widget build(BuildContext context) {
    final primary = context.colors.primary;
    return Container(
      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: MetroSpacing.xs),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: primary.withValues(alpha: .14),
        borderRadius: MetroRadius.brMd,
      ),
      child: Text(
        code,
        style: context.text.labelLarge?.copyWith(color: primary),
      ),
    );
  }
}
