import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/atoms/metro_button_content.dart';
import 'package:metro_mobile/design_system/atoms/metro_button_style.dart';
import 'package:metro_mobile/design_system/theme/metro_colors_ext.dart';
import 'package:metro_mobile/design_system/tokens/colors.dart';
import 'package:metro_mobile/design_system/tokens/radius.dart';
import 'package:metro_mobile/design_system/tokens/spacing.dart';

export 'metro_button_style.dart' show MetroButtonSize, MetroButtonVariant;

/// Nút chuẩn của app (mục 5.1). `onPressed == null` hoặc `loading` thì
/// nút bị khóa, tránh gửi trùng.
///
/// Kiểu hành khách (`friendly`): dạng viên thuốc. Nút chính phủ gradient
/// ngọc lam, có viền đáy dày [MetroButton.depth] màu `primaryEdge`, nhấn thì
/// lún xuống.
/// Mỗi màn hình chỉ nên có một nút chính. Theme staff giữ kiểu phẳng bo 14.
class MetroButton extends StatefulWidget {
  const MetroButton({
    required this.label,
    required this.onPressed,
    this.variant = MetroButtonVariant.primary,
    this.size = MetroButtonSize.md,
    this.icon,
    this.loading = false,
    this.expand = false,
    super.key,
  });

  /// Độ dày viền đáy của nút chính, cũng là quãng lún khi nhấn.
  static const depth = 4.0;

  final String label;
  final VoidCallback? onPressed;
  final MetroButtonVariant variant;
  final MetroButtonSize size;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  State<MetroButton> createState() => _MetroButtonState();
}

class _MetroButtonState extends State<MetroButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final friendly = context.metro.friendly;
    final colors = resolveButtonColors(context, widget.variant);
    final enabled = widget.onPressed != null && !widget.loading;
    final raised = friendly && widget.variant == MetroButtonVariant.primary;
    final height = friendly ? widget.size.friendlyHeight : widget.size.height;
    final shape = friendly
        ? const StadiumBorder()
        : RoundedRectangleBorder(
            borderRadius: MetroRadius.brLg,
            side: colors.border == null
                ? BorderSide.none
                : BorderSide(color: colors.border!),
          );
    final sink = raised && _down && enabled ? MetroButton.depth : 0.0;

    final face = Material(
      type: MaterialType.transparency,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: raised
            ? const ShapeDecoration(
                shape: StadiumBorder(),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: MetroColors.primaryGradient,
                ),
              )
            : ShapeDecoration(shape: shape, color: colors.bg),
        child: InkWell(
          onTap: enabled ? widget.onPressed : null,
          onHighlightChanged: raised ? (v) => setState(() => _down = v) : null,
          child: Container(
            height: height,
            padding: EdgeInsets.symmetric(horizontal: widget.size.paddingX),
            child: MetroButtonContent(
              label: widget.label,
              icon: widget.icon,
              loading: widget.loading,
              expand: widget.expand,
              size: widget.size,
              color: colors.fg,
            ),
          ),
        ),
      ),
    );

    final body = raised
        // Lớp đáy primaryEdge cố định; mặt nút trượt xuống khi nhấn. Mặt nút là
        // con không định vị nên quyết định bề rộng của cả nút.
        ? Stack(
            children: [
              const Positioned.fill(
                top: MetroButton.depth,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: StadiumBorder(),
                    color: MetroColors.primaryEdge,
                  ),
                ),
              ),
              AnimatedPadding(
                duration: const Duration(milliseconds: 70),
                padding: EdgeInsets.only(
                  top: sink,
                  bottom: MetroButton.depth - sink,
                ),
                child: face,
              ),
            ],
          )
        : face;

    final visual = Opacity(
      opacity: enabled || widget.loading ? 1 : 0.5,
      child: body,
    );
    // Nút nhỏ (sm, cao 40) vẫn có vùng chạm + vùng ngữ nghĩa 48dp.
    return Semantics(
      button: true,
      enabled: enabled,
      child: height >= MetroSpacing.minTouch
          ? visual
          : GestureDetector(
              behavior: HitTestBehavior.translucent,
              excludeFromSemantics: true,
              onTap: enabled ? widget.onPressed : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: MetroSpacing.minTouch,
                ),
                child: Align(widthFactor: 1, child: visual),
              ),
            ),
    );
  }
}
