import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/auth/login_page.dart';
import 'features/auth/register_page.dart';
import 'features/home/home_page.dart';
import 'features/profile/profile_page.dart';
import 'features/splash/splash_page.dart';
import 'providers.dart';
import 'theme.dart';
import 'app_dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final deps = await AppDependencies.load();
  runApp(
    ProviderScope(
      overrides: [depsProvider.overrideWithValue(deps)],
      child: const SmartPlanterApp(),
    ),
  );
}

class SmartPlanterApp extends StatelessWidget {
  const SmartPlanterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Розумний вазонок',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      initialRoute: SplashPage.route,
      routes: {
        SplashPage.route: (_) => const SplashPage(),
        LoginPage.route: (_) => const LoginPage(),
        RegisterPage.route: (_) => const RegisterPage(),
        HomePage.route: (_) => const HomePage(),
        ProfilePage.route: (_) => const ProfilePage(),
      },
    );
  }
}
