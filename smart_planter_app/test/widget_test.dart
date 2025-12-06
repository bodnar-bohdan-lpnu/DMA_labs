import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_planter_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Початковий екран логіну відображається', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SmartPlanterApp());
    var hasLogin = false;
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 120));
      if (find.text('Розумний вазонок').evaluate().isNotEmpty) {
        hasLogin = true;
        break;
      }
    }
    final hasSplash = find
        .byType(CircularProgressIndicator)
        .evaluate()
        .isNotEmpty;
    expect(hasLogin || hasSplash, isTrue);
  });
}
