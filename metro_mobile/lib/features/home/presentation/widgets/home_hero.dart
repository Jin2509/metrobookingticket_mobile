import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/home/presentation/widgets/home_header.dart';
import 'package:metro_mobile/features/home/presentation/widgets/home_header_shape.dart';
import 'package:metro_mobile/features/home/presentation/widgets/home_search_bar.dart';
import 'package:metro_mobile/features/home/presentation/widgets/home_train.dart';

/// Đầu Trang chủ chiếm 3 phần màn hình (nội dung 7 phần): khối xanh rừng đậm
/// đối lập với phần nội dung nền trắng, đáy hình `\__/`.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key});

  static const _heightFactor = .3;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ClipPath(
        clipper: const HomeHeaderClipper(),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [MetroColors.sidebar, MetroColors.brandDeep],
            ),
          ),
          child: CustomPaint(
            painter: const _HeroGlowPainter(),
            child: ConstrainedBox(
              // Cỡ chữ lớn thì mảng tự cao thêm, không cắt nội dung.
              constraints: BoxConstraints(
                minHeight: MediaQuery.sizeOf(context).height * _heightFactor,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  MetroSpacing.md,
                  MediaQuery.paddingOf(context).top + MetroSpacing.sm,
                  MetroSpacing.md,
                  HomeHeaderClipper.depth + MetroSpacing.sm,
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HomeHeader(),
                    MetroSpacing.gapXs,
                    HomeTrain(),
                    MetroSpacing.gapXs,
                    HomeSearchBar(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hai quầng sáng bạc hà mờ ở góc phải cho khối xanh có chiều sâu.
class _HeroGlowPainter extends CustomPainter {
  const _HeroGlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    void glow(Offset c, double r, double alpha) => canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            MetroColors.mint.withValues(alpha: alpha),
            MetroColors.mint.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    glow(Offset(size.width * .92, size.height * .05), size.width * .55, .22);
    glow(Offset(size.width * .15, size.height * 1.05), size.width * .45, .12);
  }

  @override
  bool shouldRepaint(_HeroGlowPainter oldDelegate) => false;
}
