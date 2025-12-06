import 'package:flutter/material.dart';

import '../../app_dependencies.dart';
import '../../utils/validators.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/form_card.dart';
import '../../widgets/primary_button.dart';
import '../home/home_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  static const String route = '/login';

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final TextEditingController emailController = TextEditingController();
  late final TextEditingController passwordController = TextEditingController();
  late final AppDependencies deps;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loaded = await AppDependencies.load();
    if (!mounted) return;
    setState(() {
      deps = loaded;
      loading = false;
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    final emailError = validateEmail(email);
    final passError = validatePassword(password);
    if (emailError != null || passError != null) {
      _show(emailError ?? passError!);
      return;
    }
    final hasNet = await deps.connectivity.hasConnection();
    if (!hasNet) {
      _show('Немає інтернету. Використовуємо офлайн режим.');
    }
    final user = await deps.authRepository.login(
      email: email,
      password: password,
    );
    if (user == null) {
      _show('Невірні дані або користувач не зареєстрований');
      return;
    }
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, HomePage.route);
  }

  void _show(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return AppShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Розумний вазонок',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'Увійдіть, щоб пильнувати стан рослини.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          const SizedBox(height: 24),
          FormCard(
            child: Column(
              children: [
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Пошта',
                    prefixIcon: Icon(Icons.mail_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Пароль',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
                const SizedBox(height: 16),
                PrimaryButton(label: 'Увійти', onPressed: _login),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, RegisterPage.route),
                  child: const Text('Створити акаунт'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
