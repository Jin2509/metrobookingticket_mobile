import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/atoms/metro_glyph_painter.dart';

/// Bộ biểu tượng vẽ riêng của app: một màu, nét đều, nền khối nhạt.
enum MetroGlyphKind { ticket, parking, map, diagram }

class MetroGlyph extends StatelessWidget {
  const MetroGlyph(this.kind, {required this.color, this.size = 48, super.key});

  final MetroGlyphKind kind;

  /// Màu nét; nền khối là cùng màu, nhạt hơn.
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: MetroGlyphPainter(kind, color),
    ),
  );
}
