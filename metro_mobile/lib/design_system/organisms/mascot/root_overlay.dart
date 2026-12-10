import 'package:flutter/widgets.dart';

/// Overlay gốc để Futu hiện lên trên mọi màn hình.
///
/// `rootNavigatorKey.currentContext` là context của chính Navigator, mà Overlay
/// lại là con của Navigator, nên `Overlay.of` từ context đó không tìm thấy gì.
/// Trường hợp này lấy thẳng overlay của Navigator.
OverlayState? rootOverlayOf(BuildContext context) {
  if (context is StatefulElement && context.state is NavigatorState) {
    final navigator = context.state as NavigatorState;
    return navigator.overlay;
  }
  return Overlay.maybeOf(context, rootOverlay: true);
}
