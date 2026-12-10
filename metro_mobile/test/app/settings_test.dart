import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('đổi ngôn ngữ en, lưu lại', (tester) async {
    final c = await pumpPassengerAt(tester, '/p/account');
    expect(find.text('Cài đặt'), findsOneWidget);
    expect(find.text('Giao diện'), findsNothing);
    expect(find.text('Trang chủ'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('EN'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('EN'));
    await settle(tester);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Account'), findsWidgets);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('locale'), 'en');
    await unmount(tester, c);
  });

  testWidgets('Staff: cũng đổi được ngôn ngữ', (tester) async {
    final c = await pumpStaffAt(tester, '/s/account');
    expect(find.text('Ngôn ngữ'), findsOneWidget);
    await unmount(tester, c);
  });
}
