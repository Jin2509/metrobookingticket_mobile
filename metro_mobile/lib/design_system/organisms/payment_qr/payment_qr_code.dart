import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:metro_mobile/core/qr/qr_image.dart';
import 'package:metro_mobile/design_system/atoms/metro_button.dart';
import 'package:metro_mobile/design_system/tokens/radius.dart';
import 'package:metro_mobile/design_system/tokens/spacing.dart';
import 'package:metro_mobile/l10n/l10n.dart';

/// QR thanh toán. Hết 10 phút thì vô hiệu QR và hiện "Tạo mã mới".
class PaymentQrCode extends StatelessWidget {
  const PaymentQrCode({
    required this.data,
    required this.expired,
    this.imageUrl,
    this.onRenew,
    super.key,
  });

  final String data;
  final bool expired;
  final String? imageUrl;
  final VoidCallback? onRenew;

  @override
  Widget build(BuildContext context) {
    const qrSize = 240.0;
    final Widget qr = data.isNotEmpty || imageUrl == null
        ? QrImage(data: data)
        : Image.network(imageUrl!, width: qrSize, height: qrSize);
    return Container(
      padding: const EdgeInsets.all(MetroSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: MetroRadius.brXl,
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (expired)
            Opacity(
              opacity: .2,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: qr,
              ),
            )
          else
            qr,
          if (expired)
            MetroButton(
              label: context.l10n.newCode,
              icon: LucideIcons.refreshCw,
              onPressed: onRenew,
            ),
        ],
      ),
    );
  }
}
