import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:metro_mobile/design_system/design_system.dart';
import 'package:metro_mobile/features/home/presentation/widgets/home_header.dart';
import 'package:metro_mobile/features/home/presentation/widgets/home_header_shape.dart';
import 'package:metro_mobile/features/home/presentation/widgets/home_search_bar.dart';

/// Đầu Trang chủ chiếm 3 phần màn hình (nội dung 7 phần): trắng ở trên cùng,
/// pha dần sang xanh thương hiệu, đáy hình `\__/`.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key});

  static const _heightFactor = .3;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ClipPath(
        clipper: const HomeHeaderClipper(),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, .35, 1],
              colors: [
                MetroColors.card,
                MetroColors.secondary,
                MetroColors.heroTint,
              ],
            ),
          ),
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
                children: [HomeHeader(), MetroSpacing.gapSm, HomeSearchBar()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
