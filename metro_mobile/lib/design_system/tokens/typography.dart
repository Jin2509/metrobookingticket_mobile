import 'package:flutter/painting.dart';

/// Thang chữ (mục 3.4): Be Vietnam Pro, font làm riêng cho tiếng Việt nên dấu
/// rõ ở cỡ nhỏ. Chữ thường w500, nhãn w600, tiêu đề w800 cho nổi trên nền
/// navy. Tiêu đề lớn hơi khít chữ để gọn và mạnh.
abstract final class MetroTypography {
  static const fontFamily = 'BeVietnamPro';

  static const display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 30,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.4,
  );

  static const title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w800,
    height: 1.27,
    letterSpacing: -0.2,
  );

  static const titleSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.35,
  );

  static const body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );

  static const label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  /// Ứng với `StatCard` trên web (text-2xl bold).
  static const stat = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.3,
  );
}
