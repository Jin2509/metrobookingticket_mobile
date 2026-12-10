import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/design_system.dart';

/// Vạch kéo ở đầu sheet bản đồ.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: MetroSpacing.xs),
      width: 36,
      height: 4,
      decoration: BoxDecoration(
        color: context.metro.border,
        borderRadius: MetroRadius.brPill,
      ),
    ),
  );
}

/// Tiêu đề của sheet bản đồ.
class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: context.text.titleMedium);
}
