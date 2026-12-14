import 'package:flutter/painting.dart';

/// Bảng màu gốc, quy đổi từ `src/styles.css` của web (mục 3.1–3.3).
///
/// Widget không đọc trực tiếp lớp này. Màu đi qua `ThemeData` và
/// `MetroColorsExt` để đổi được theo theme (light, dark, staff).
abstract final class MetroColors {
  // Passenger (mặc định): nền navy đậm như màn soát vé, thẻ xanh đen, điểm
  // nhấn xanh ngọc lam. Toàn app dùng chung một tông tối.
  static const background = Color(0xFF06192C);
  static const foreground = Color(0xFFEAF1F6);
  static const card = Color(0xFF142A41);

  /// Xanh ngọc lam cho nút, liên kết, icon đang chọn: 8,4:1 trên nền navy.
  static const primary = Color(0xFF00BEC7);

  /// Chữ/icon đặt trên nền [primary]: navy đậm (chữ trắng trên ngọc lam chỉ
  /// đạt khoảng 2,2:1).
  static const onPrimary = Color(0xFF06192C);

  /// Chữ trắng đặt trên khối nền tối ([brandDeep], [sidebar], ảnh).
  static const primaryForeground = Color(0xFFFFFFFF);

  /// Đầu trên gradient của nút chính (sang [primary] ở đáy) và viền đáy dày
  /// [primaryEdge] để nút trông nổi như viên kẹo.
  static const primaryGradientStart = Color(0xFF3FDCE3);
  static const primaryGradient = [primaryGradientStart, primary];
  static const primaryEdge = Color(0xFF00848B);

  /// Nền chip, ô đang chọn, ô tròn chứa icon.
  static const secondary = Color(0xFF1B3550);

  /// Khối nổi bật đậm hơn thẻ: đầu trang, thẻ số liệu, intro.
  static const brandDeep = Color(0xFF0A3A47);

  /// Ngọc lam sáng: chữ/điểm nhấn nhỏ trên nền [brandDeep] hoặc [sidebar].
  static const mint = Color(0xFF7FE9EE);

  /// Riêng Hành trình xanh: giữ sắc lá để màn này vẫn "xanh".
  static const greenDeep = Color(0xFF0A5A4A);
  static const greenAccent = Color(0xFF7CF0B5);

  /// Nền ô nhập: sáng hơn thẻ một bậc để vẫn thấy khi nằm trong thẻ.
  static const muted = Color(0xFF1B3550);

  /// Chữ phụ: sáng hơn chữ phụ của staff để nổi trên nền navy (≥ 6:1).
  static const mutedForeground = Color(0xFFA9BCCB);
  static const accent = Color(0xFFF3821D);
  static const accentForeground = Color(0xFFFFC58F);
  static const destructive = Color(0xFFFF6467);
  static const success = Color(0xFF3CC46B);
  static const bus = Color(0xFF4EA739);
  static const border = Color(0xFF223D58);

  /// Bóng đổ cho sheet/nút nổi trên bản đồ.
  static const shadow = Color(0x55000000);

  /// Bóng thẻ: trên nền tối chỉ cần một lớp mờ để thẻ hơi nhô lên.
  static const cardShadow = [
    BoxShadow(color: Color(0x40000000), blurRadius: 18, offset: Offset(0, 6)),
  ];

  // Thương hiệu tối (Staff Shell, màn Auth, cảnh 3D).
  static const sidebar = Color(0xFF06192C);
  static const sidebarForeground = Color(0xFFCBDAE2);
  static const sidebarPrimary = Color(0xFF00BEC7);
  static const sidebarAccent = Color(0xFF142A41);

  // Đỏ trên nền tối
  static const darkDestructive = Color(0xFFFF6467);
}
