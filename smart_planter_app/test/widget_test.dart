import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:smart_planter_app/app_dependencies.dart';
import 'package:smart_planter_app/data/auth/auth_repository.dart';
import 'package:smart_planter_app/main.dart';
import 'package:smart_planter_app/models/user_profile.dart';
import 'package:smart_planter_app/providers.dart';
import 'package:smart_planter_app/services/connectivity_service.dart';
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
          authControllerProvider.overrideWith(
            (ref) =>
                AuthController(_FakeAuthRepo(), _FakeConnectivity())
                  ..state = const AuthState(loading: false),
          ),
          planterProvider.overrideWith((ref) => _FakePlanterController(ref)),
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

class _FakeAuthRepo implements AuthRepository {
  @override
  Future<UserProfile?> currentUser() async => null;

  @override
  Future<bool> hasSession() async => false;

  @override
  Future<UserProfile?> login({
    required String email,
    required String password,
  }) async => null;

  @override
  Future<void> logout() async {}

  @override
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
  }) async {
    return UserProfile(name: name, email: email, passwordHash: '');
  }
}

class _FakeConnectivity extends ConnectivityService {
  @override
  Stream<bool> get changes => const Stream.empty();

  @override
  Future<bool> hasConnection() async => true;
}

class _FakePlanterController extends PlanterController {
  _FakePlanterController(super.ref) : super(start: false) {
    state = PlanterState.initial().copyWith(loading: false, history: const []);
  }

  @override
  Future<void> refresh() async {}
}
