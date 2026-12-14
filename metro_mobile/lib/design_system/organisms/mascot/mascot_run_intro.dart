import 'dart:async';

import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/organisms/mascot/metro_mascot.dart';
import 'package:metro_mobile/design_system/organisms/mascot/metro_train_painter.dart';
import 'package:metro_mobile/design_system/organisms/mascot/root_overlay.dart';
import 'package:metro_mobile/design_system/theme/metro_colors_ext.dart';
import 'package:metro_mobile/design_system/tokens/colors.dart';
import 'package:metro_mobile/design_system/tokens/radius.dart';
import 'package:metro_mobile/design_system/tokens/spacing.dart';

/// Intro khoảng 3,4 giây sau khi đăng nhập: một đoàn tàu chạy vụt qua màn
/// hình, rồi Futu bật lên với bong bóng `greeting` ("Xin chào, …!"). Tự ẩn và
/// không chặn thao tác, kể cả khi màn phía sau đang chuyển.
abstract final class MascotRunIntro {
  static OverlayEntry? _current;

  static void show(
    BuildContext context, {
    required String greeting,
    required String message,
  }) {
    final overlay = rootOverlayOf(context);
    if (overlay == null) return;
    if (_current?.mounted ?? false) _current!.remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _IntroView(
        greeting: greeting,
        message: message,
        onDone: () {
          if (identical(_current, entry)) {
            if (entry.mounted) entry.remove();
            _current = null;
          }
        },
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }
}

class _IntroView extends StatefulWidget {
  const _IntroView({
    required this.greeting,
    required this.message,
    required this.onDone,
  });

  final String greeting;
  final String message;
  final VoidCallback onDone;

  @override
  State<_IntroView> createState() => _IntroViewState();
}

class _IntroViewState extends State<_IntroView>
    with SingleTickerProviderStateMixin {
  late final _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  );

  Animation<double> _interval(double from, double to, Curve curve) =>
      CurvedAnimation(
        parent: _run,
        curve: Interval(from, to, curve: curve),
      );

  late final _backdrop = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 8),
    TweenSequenceItem(tween: ConstantTween(1), weight: 82),
    TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 10),
  ]).animate(_run);

  /// Tàu chạy hết màn hình trong nửa đầu.
  late final _train = _interval(.04, .52, Curves.easeInOutCubic);
  late final _mascot = _interval(.46, .7, Curves.elasticOut);
  late final _bubble = _interval(.58, .72, Curves.easeOutBack);
  late final _message = _interval(.66, .8, Curves.easeOut);

  @override
  void initState() {
    super.initState();
    unawaited(
      _run.forward().whenComplete(() {
        if (mounted) widget.onDone();
      }),
    );
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.metro;
    return IgnorePointer(
      child: FadeTransition(
        opacity: _backdrop,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [MetroColors.sidebar, MetroColors.brandDeep],
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ScaleTransition(
                  scale: _bubble,
                  alignment: Alignment.bottomCenter,
                  child: Semantics(
                    liveRegion: true,
                    child: _SpeechBubble(text: widget.greeting),
                  ),
                ),
                MetroSpacing.gapXs,
                ScaleTransition(
                  scale: _mascot,
                  alignment: Alignment.bottomCenter,
                  child: const MetroMascot(size: 132, mood: MascotMood.happy),
                ),
                MetroSpacing.gapSm,
                _TrainTrack(progress: _train),
                MetroSpacing.gapLg,
                FadeTransition(
                  opacity: _message,
                  child: Padding(
                    padding: MetroSpacing.screenPadding,
                    child: Text(
                      widget.message,
                      textAlign: TextAlign.center,
                      style: context.text.bodyLarge?.copyWith(
                        color: m.sidebarForeground,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bong bóng lời chào ngọc lam, đuôi chỉ xuống Futu.
class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            color: MetroColors.primary,
            borderRadius: MetroRadius.brXl,
            boxShadow: [BoxShadow(color: Color(0x40000000), blurRadius: 24)],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: MetroSpacing.lg,
              vertical: MetroSpacing.sm,
            ),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: context.text.titleLarge?.copyWith(
                color: MetroColors.onPrimary,
              ),
            ),
          ),
        ),
        CustomPaint(size: const Size(20, 10), painter: _TailPainter()),
      ],
    );
  }
}

class _TailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width / 2, size.height)
        ..close(),
      Paint()..color = MetroColors.primary,
    );
  }

  @override
  bool shouldRepaint(_TailPainter oldDelegate) => false;
}

/// Đường ray ngang màn hình, đoàn tàu đi từ trái sang phải theo [progress].
/// Phía sau tàu có vệt sáng bạc hà để thấy tốc độ.
class _TrainTrack extends StatelessWidget {
  const _TrainTrack({required this.progress});

  final Animation<double> progress;

  static const _cars = 4;
  static const _rail = 4.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final length = MetroTrainPainter.length(_cars);
    return SizedBox(
      height: MetroTrainPainter.carHeight + 24,
      width: width,
      child: AnimatedBuilder(
        animation: progress,
        builder: (_, _) {
          final left = -length + (width + length) * progress.value;
          return Stack(
            children: [
              // Ray và tà vẹt.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _rail,
                child: ColoredBox(
                  color: MetroColors.primaryForeground.withValues(alpha: .22),
                ),
              ),
              // Vệt sáng phía sau đuôi tàu.
              if (progress.value > 0 && progress.value < 1)
                Positioned(
                  left: (left - 160).clamp(-160, width),
                  width: 160,
                  bottom: _rail + 10,
                  height: MetroTrainPainter.carHeight - 14,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0x007CF0B5), Color(0x557CF0B5)],
                      ),
                    ),
                  ),
                ),
              Positioned.fill(
                bottom: _rail,
                child: CustomPaint(painter: MetroTrainPainter(left: left)),
              ),
            ],
          );
        },
      ),
    );
  }
}
