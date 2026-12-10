import 'dart:io';

import 'package:flutter/services.dart';

/// Nạp Quicksand + Lucide để golden hiển thị chữ thật thay vì ô vuông.
Future<void> loadAppFonts() async {
  final quicksand = FontLoader('Quicksand');
  for (final w in [500, 600, 700]) {
    quicksand.addFont(_read('assets/fonts/Quicksand-$w.ttf'));
  }
  await quicksand.load();

  final lucide = FontLoader('packages/lucide_icons_flutter/Lucide')
    ..addFont(
      rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
    );
  await lucide.load();
}

Future<ByteData> _read(String path) async {
  final bytes = await File(path).readAsBytes();
  return ByteData.sublistView(bytes);
}
