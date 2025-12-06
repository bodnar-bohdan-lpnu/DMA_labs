import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/auth_controller.dart';
import '../auth/login_page.dart';
import '../home/home_page.dart';

class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  static const String route = '/';
  static bool _bootstrapped = false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!_bootstrapped) {
      _bootstrapped = true;
      Future.microtask(
        () => ref.read(authControllerProvider.notifier).bootstrap(),
      );
    }

    ref.listen<AuthState>(authControllerProvider, (prev, next) {
      if (next.loading) return;
      final target = next.user != null ? HomePage.route : LoginPage.route;
      Navigator.pushReplacementNamed(context, target);
      if (next.offline) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Працюємо в офлайн режимі')),
        );
      }
    });

    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
