import 'package:flutter/material.dart';

import '../../app_dependencies.dart';
import '../auth/login_page.dart';
import '../home/home_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  static const String route = '/';

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final deps = await AppDependencies.load();
    final hasSession = await deps.authRepository.hasSession();
    final user = await deps.authRepository.currentUser();
    final online = await deps.connectivity.hasConnection();
    if (!mounted) return;
    if (hasSession && user != null) {
      Navigator.pushReplacementNamed(
        context,
        HomePage.route,
        arguments: HomeArgs(offline: !online, autoLogin: true),
      );
    } else {
      Navigator.pushReplacementNamed(context, LoginPage.route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
