import 'package:flutter/material.dart';
import 'package:metro_mobile/l10n/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

/// Mở Google Maps chỉ đường tới toạ độ (Maps tự lấy vị trí hiện tại).
Future<void> openDirections(
  BuildContext context,
  double lat,
  double lng, {
  String mode = 'walking',
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.l10n.directionsFailed;
  final uri = Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'destination': '$lat,$lng',
    'travelmode': mode,
  });
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object {
    ok = false;
  }
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(failed)));
}
