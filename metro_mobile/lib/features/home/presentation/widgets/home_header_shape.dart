import 'package:flutter/material.dart';

/// Mảng đầu Trang chủ hình `\__/`: hai cạnh vát vào một đáy phẳng, các góc bo
/// nhẹ.
class HomeHeaderClipper extends CustomClipper<Path> {
  const HomeHeaderClipper();

  /// Độ cao phần vát.
  static const depth = 36.0;

  /// Độ rộng mỗi cạnh vát.
  static const _slant = 56.0;
  static const _round = 16.0;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final shoulder = h - depth;
    // Vector đơn vị dọc cạnh vát, để bo góc đều hai đầu.
    const edge = Offset(_slant, depth);
    final u = edge / edge.distance * _round;
    return Path()
      ..lineTo(w, 0)
      ..lineTo(w, shoulder - _round)
      ..quadraticBezierTo(w, shoulder, w - u.dx, shoulder + u.dy)
      ..lineTo(w - _slant + u.dx, h - u.dy)
      ..quadraticBezierTo(w - _slant, h, w - _slant - _round, h)
      ..lineTo(_slant + _round, h)
      ..quadraticBezierTo(_slant, h, _slant - u.dx, h - u.dy)
      ..lineTo(u.dx, shoulder + u.dy)
      ..quadraticBezierTo(0, shoulder, 0, shoulder - _round)
      ..close();
  }

  @override
  bool shouldReclip(HomeHeaderClipper oldClipper) => false;
}
