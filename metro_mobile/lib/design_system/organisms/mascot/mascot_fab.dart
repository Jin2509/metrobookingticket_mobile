import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/organisms/mascot/metro_mascot.dart';
import 'package:metro_mobile/design_system/theme/metro_colors_ext.dart';
import 'package:metro_mobile/design_system/tokens/colors.dart';

/// Nút Trợ lý nổi: chỉ có Futu đứng trên quầng sáng màu chủ đạo, không nền
/// tròn, không viền. Nhấn thì hơi thu lại. Vùng chạm 64dp.
class MascotFab extends StatefulWidget {
  const MascotFab({required this.tooltip, required this.onPressed, super.key});

  final String tooltip;
  final VoidCallback onPressed;

  static const _size = 64.0;

  @override
  State<MascotFab> createState() => _MascotFabState();
}

class _MascotFabState extends State<MascotFab> {
  bool _down = false;

  void _set(bool v) => setState(() => _down = v);

  @override
  Widget build(BuildContext context) {
    final glow = context.colors.primary;
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        label: widget.tooltip,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _set(true),
          onTapCancel: () => _set(false),
          onTapUp: (_) => _set(false),
          onTap: widget.onPressed,
          child: AnimatedScale(
            scale: _down ? .9 : 1,
            duration: const Duration(milliseconds: 90),
            child: SizedBox.square(
              dimension: MascotFab._size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Quầng sáng mờ dần ra mép, không thành vòng tròn rõ.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          glow.withValues(alpha: .32),
                          glow.withValues(alpha: 0),
                        ],
                      ),
                    ),
                    child: const SizedBox.square(dimension: MascotFab._size),
                  ),
                  // Bóng mềm dưới chân để Futu như đang lơ lửng.
                  Positioned(
                    bottom: 4,
                    child: Container(
                      width: 30,
                      height: 6,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        boxShadow: const [
                          BoxShadow(color: MetroColors.shadow, blurRadius: 8),
                        ],
                      ),
                    ),
                  ),
                  const IgnorePointer(child: MetroMascot(size: 50)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
