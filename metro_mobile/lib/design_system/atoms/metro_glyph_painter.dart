import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/atoms/metro_glyph.dart';

/// Vẽ trên khung 48×48: nét đều một màu, nền khối cùng màu nhạt.
class MetroGlyphPainter extends CustomPainter {
  const MetroGlyphPainter(this.kind, this.color);

  final MetroGlyphKind kind;
  final Color color;

  Paint get _tint => Paint()..color = color.withValues(alpha: .16);
  Paint get _solid => Paint()..color = color;
  Paint get _stroke => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.8
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48, size.height / 48);
    switch (kind) {
      case MetroGlyphKind.ticket:
        _ticket(canvas);
      case MetroGlyphKind.parking:
        _parking(canvas);
      case MetroGlyphKind.map:
        _map(canvas);
      case MetroGlyphKind.diagram:
        _diagram(canvas);
    }
  }

  void _shape(Canvas canvas, Path path) => canvas
    ..drawPath(path, _tint)
    ..drawPath(path, _stroke);

  /// Vé có hai khuyết bên và đường xé.
  void _ticket(Canvas canvas) {
    _shape(
      canvas,
      Path()
        ..moveTo(9, 11)
        ..lineTo(39, 11)
        ..quadraticBezierTo(43, 11, 43, 15)
        ..lineTo(43, 19)
        ..arcToPoint(
          const Offset(43, 29),
          radius: const Radius.circular(5),
          clockwise: false,
        )
        ..lineTo(43, 33)
        ..quadraticBezierTo(43, 37, 39, 37)
        ..lineTo(9, 37)
        ..quadraticBezierTo(5, 37, 5, 33)
        ..lineTo(5, 29)
        ..arcToPoint(
          const Offset(5, 19),
          radius: const Radius.circular(5),
          clockwise: false,
        )
        ..lineTo(5, 15)
        ..quadraticBezierTo(5, 11, 9, 11)
        ..close(),
    );
    for (final y in [17.0, 24.0, 31.0]) {
      canvas.drawLine(Offset(31, y - 1), Offset(31, y + 1), _stroke);
    }
    canvas
      ..drawLine(const Offset(14, 20), const Offset(23, 20), _stroke)
      ..drawLine(const Offset(14, 28), const Offset(20, 28), _stroke);
  }

  /// Biển bãi xe.
  void _parking(Canvas canvas) {
    _shape(
      canvas,
      Path()
        ..addRRect(RRect.fromLTRBR(7, 7, 41, 41, const Radius.circular(10))),
    );
    canvas.drawPath(
      Path()
        ..moveTo(19, 34)
        ..lineTo(19, 15)
        ..lineTo(26, 15)
        ..cubicTo(34, 15, 34, 26, 26, 26)
        ..lineTo(19, 26),
      _stroke..strokeWidth = 3.4,
    );
  }

  /// Bản đồ gấp ba với ghim vị trí.
  void _map(Canvas canvas) {
    _shape(
      canvas,
      Path()
        ..moveTo(6, 17)
        ..lineTo(18, 12)
        ..lineTo(30, 17)
        ..lineTo(42, 12)
        ..lineTo(42, 36)
        ..lineTo(30, 41)
        ..lineTo(18, 36)
        ..lineTo(6, 41)
        ..close(),
    );
    canvas
      ..drawLine(const Offset(18, 12), const Offset(18, 36), _stroke)
      ..drawLine(const Offset(30, 28), const Offset(30, 41), _stroke)
      ..drawPath(
        Path()
          ..moveTo(31, 26)
          ..cubicTo(19, 14, 23, 4, 31, 4)
          ..cubicTo(39, 4, 43, 14, 31, 26),
        _solid,
      )
      ..drawCircle(const Offset(31, 12), 3, Paint()..color = Colors.white);
  }

  /// Hai tuyến cắt nhau tại ga trung chuyển.
  void _diagram(Canvas canvas) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(10, 38)
          ..lineTo(15, 38)
          ..lineTo(33, 10)
          ..lineTo(38, 10),
        _stroke,
      )
      ..drawLine(const Offset(10, 15), const Offset(38, 33), _stroke);
    for (final (at, r) in const [
      (Offset(9, 38), 4.0),
      (Offset(39, 10), 4.0),
      (Offset(9, 14), 4.0),
      (Offset(39, 34), 4.0),
      (Offset(23.5, 24), 6.0),
    ]) {
      canvas
        ..drawCircle(at, r, Paint()..color = Colors.white)
        ..drawCircle(at, r, _tint)
        ..drawCircle(at, r, _stroke);
    }
  }

  @override
  bool shouldRepaint(MetroGlyphPainter old) =>
      old.kind != kind || old.color != color;
}
