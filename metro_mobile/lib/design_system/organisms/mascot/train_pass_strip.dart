import 'dart:async';

import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/organisms/mascot/metro_train_painter.dart';
import 'package:metro_mobile/design_system/tokens/colors.dart';

/// Dải đường ray mảnh, thỉnh thoảng có một đoàn tàu nhỏ chạy vụt qua từ trái
/// sang phải. Chạy một lần khi hiện ra, lặp lại sau mỗi [interval] và mỗi khi
/// [replay] đổi giá trị (ví dụ người dùng bấm lại tab). Giữa các lượt chỉ còn
/// đường ray, không có hoạt ảnh nên không tốn pin. Bỏ qua khi người dùng tắt
/// chuyển động.
class TrainPassStrip extends StatefulWidget {
  const TrainPassStrip({
    this.replay = 0,
    this.interval = const Duration(minutes: 1),
    this.height = 30,
    super.key,
  });

  final int replay;
  final Duration interval;
  final double height;

  @override
  State<TrainPassStrip> createState() => _TrainPassStripState();
}

class _TrainPassStripState extends State<TrainPassStrip>
    with SingleTickerProviderStateMixin {
  late final _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  late final _progress = CurvedAnimation(
    parent: _run,
    curve: Curves.easeInOutCubic,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.interval, (_) => _play());
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  @override
  void didUpdateWidget(TrainPassStrip old) {
    super.didUpdateWidget(old);
    if (old.replay != widget.replay) _play();
  }

  void _play() {
    if (!mounted || MediaQuery.disableAnimationsOf(context)) return;
    _run.forward(from: 0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _progress,
            builder: (_, _) => CustomPaint(
              painter: _StripPainter(
                progress: _progress.value,
                running: _run.isAnimating,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StripPainter extends CustomPainter {
  const _StripPainter({required this.progress, required this.running});

  final double progress;
  final bool running;

  static const _cars = 3;
  static const _rail = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final railY = size.height - _rail;
    // Ray đứt quãng mờ, luôn hiện để dải không bị trống.
    final rail = Paint()
      ..color = MetroColors.primaryForeground.withValues(alpha: .18)
      ..strokeWidth = _rail;
    for (var x = 0.0; x < size.width; x += 14) {
      canvas.drawLine(Offset(x, railY), Offset(x + 8, railY), rail);
    }
    if (!running) return;

    // Vẽ tàu ở tỉ lệ nhỏ để vừa chiều cao dải.
    final scale = (size.height - _rail) / (MetroTrainPainter.carHeight + 8);
    final length = MetroTrainPainter.length(_cars) * scale;
    final left = -length + (size.width + length) * progress;

    // Vệt sáng phía sau đuôi tàu.
    final trail = Rect.fromLTWH(
      left - 90,
      railY - size.height * .55,
      90,
      size.height * .4,
    );
    canvas
      ..drawRect(
        trail,
        Paint()
          ..shader = LinearGradient(
            colors: [
              MetroColors.mint.withValues(alpha: 0),
              MetroColors.mint.withValues(alpha: .35),
            ],
          ).createShader(trail),
      )
      ..save()
      ..scale(scale);
    MetroTrainPainter(
      left: left / scale,
      cars: _cars,
    ).paint(canvas, Size(size.width / scale, railY / scale));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      old.progress != progress || old.running != running;
}
