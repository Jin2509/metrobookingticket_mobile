import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/design_system.dart';

/// Chấm vị trí hiện tại: tâm đặc, quầng mờ cùng màu chủ đạo.
class BusMeDot extends StatelessWidget {
  const BusMeDot({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.withValues(alpha: .2),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: c,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
          ),
        ),
      ),
    );
  }
}

/// Trạm dừng: đặc ở đầu/cuối tuyến và trạm đang chọn, rỗng ở trạm giữa.
class BusStopDot extends StatelessWidget {
  const BusStopDot({required this.color, required this.filled, super.key});
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: filled ? color : Colors.white,
      shape: BoxShape.circle,
      border: Border.all(color: filled ? Colors.white : color, width: 2.5),
      boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 3)],
    ),
  );
}
