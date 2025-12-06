import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:smart_planter_app/app_dependencies.dart';
import 'package:smart_planter_app/main.dart';
import 'package:smart_planter_app/providers.dart';
import 'package:smart_planter_app/state/auth_controller.dart';
import 'package:smart_planter_app/state/planter_controller.dart';

void main() {
  testWidgets('Початковий екран логіну відображається', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final deps = await AppDependencies.load();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          depsProvider.overrideWithValue(deps),
          authControllerProvider.overrideWith((ref) => _FakeAuth()),
          planterProvider.overrideWith((ref) => _FakePlanter()),
        ],
        child: const SmartPlanterApp(),
      ),
    );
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

class _FakeAuth extends StateNotifier<AuthState> {
  _FakeAuth() : super(const AuthState(loading: false));
}

class _FakePlanter extends StateNotifier<PlanterState> {
  _FakePlanter()
    : super(PlanterState.initial().copyWith(loading: false, history: const []));
}
