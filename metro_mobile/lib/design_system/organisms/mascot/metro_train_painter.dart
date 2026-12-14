import 'package:flutter/rendering.dart';
import 'package:metro_mobile/design_system/tokens/colors.dart';

/// Đoàn tàu Metro nhìn ngang, đầu tàu quay sang phải: thân trắng, dải cửa sổ
/// xanh rừng, vạch bạc hà. Vẽ sát đáy khung, rộng [length] theo [cars] toa.
class MetroTrainPainter extends CustomPainter {
  const MetroTrainPainter({required this.left, this.cars = 4});

  /// Mép trái đoàn tàu theo trục x của khung vẽ.
  final double left;
  final int cars;

  static const carWidth = 148.0;
  static const carHeight = 58.0;
  static const gap = 6.0;
  static const _wheel = 7.0;

  static double length(int cars) => cars * carWidth + (cars - 1) * gap;

  static const _body = Color(0xFFFFFFFF);
  static const _shade = Color(0xFFDCE7E3);
  static const _window = MetroColors.brandDeep;
  static const _glass = Color(0xFF1C7A65);
  static const _wheelColor = Color(0xFF15302A);

  @override
  void paint(Canvas canvas, Size size) {
    final top = size.height - carHeight - _wheel;
    for (var i = 0; i < cars; i++) {
      final x = left + i * (carWidth + gap);
      if (x > size.width || x + carWidth < 0) continue;
      _car(
        canvas,
        Rect.fromLTWH(x, top, carWidth, carHeight),
        lead: i == cars - 1,
      );
      // Khớp nối giữa hai toa.
      if (i < cars - 1) {
        canvas.drawRect(
          Rect.fromLTWH(
            x + carWidth,
            top + carHeight * .3,
            gap,
            carHeight * .45,
          ),
          Paint()..color = _wheelColor,
        );
      }
    }
  }

  void _car(Canvas canvas, Rect r, {required bool lead}) {
    // Đầu tàu bo tròn mạnh phía trước để thấy hướng chạy.
    final body = RRect.fromRectAndCorners(
      r,
      topLeft: const Radius.circular(10),
      bottomLeft: const Radius.circular(6),
      topRight: Radius.circular(lead ? 34 : 10),
      bottomRight: const Radius.circular(6),
    );
    canvas
      ..drawRRect(body, Paint()..color = _body)
      // Bóng nhẹ ở nửa dưới thân.
      ..drawRect(
        Rect.fromLTWH(r.left, r.bottom - 10, r.width, 10),
        Paint()..color = _shade,
      )
      // Dải cửa sổ.
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(r.left + 8, r.top + 10, r.width - (lead ? 40 : 16), 20),
          const Radius.circular(6),
        ),
        Paint()..color = _window,
      )
      // Vạch thương hiệu.
      ..drawRect(
        Rect.fromLTWH(r.left, r.top + 36, r.width - (lead ? 4 : 0), 5),
        Paint()..color = MetroColors.mint,
      );
    // Kính chia ô.
    final glass = Paint()..color = _glass;
    final panes = lead ? 3 : 4;
    final paneW = (r.width - (lead ? 40 : 16) - 8) / panes;
    for (var k = 0; k < panes; k++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(r.left + 12 + k * paneW, r.top + 13, paneW - 6, 14),
          const Radius.circular(3),
        ),
        glass,
      );
    }
    if (lead) {
      // Kính lái và đèn pha.
      canvas
        ..drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(r.right - 28, r.top + 10, 20, 20),
            topRight: const Radius.circular(16),
            topLeft: const Radius.circular(4),
            bottomLeft: const Radius.circular(4),
            bottomRight: const Radius.circular(4),
          ),
          Paint()..color = _window,
        )
        ..drawCircle(
          Offset(r.right - 7, r.bottom - 16),
          3.5,
          Paint()..color = const Color(0xFFFFD27A),
        );
    }
    // Bánh xe.
    final wheel = Paint()..color = _wheelColor;
    for (final cx in [r.left + 24, r.left + 44, r.right - 44, r.right - 24]) {
      canvas.drawCircle(Offset(cx, r.bottom + 1), _wheel, wheel);
    }
  }

  @override
  bool shouldRepaint(MetroTrainPainter old) =>
      old.left != left || old.cars != cars;
}
