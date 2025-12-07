import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/auth_controller.dart';
import '../../utils/validators.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/form_card.dart';
import '../../widgets/primary_button.dart';
import '../home/home_page.dart';
import 'register_page.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  static const String route = '/login';

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  late final TextEditingController emailController = TextEditingController();
  late final TextEditingController passwordController = TextEditingController();
  String? emailError;
  String? passwordError;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _validateFields() {
    setState(() {
      emailError = validateEmail(emailController.text);
      passwordError = validatePassword(passwordController.text);
    });
  }

  bool _hasInputErrors() {
    _validateFields();
    return emailError != null || passwordError != null;
  }

  Future<void> _login() async {
    if (_hasInputErrors()) return;
    final email = emailController.text.trim();
    final password = passwordController.text;
    final authCtrl = ref.read(authControllerProvider.notifier);
    final success = await authCtrl.login(email, password);
    final auth = ref.read(authControllerProvider);
    if (!success) {
      _show(auth.error ?? 'Невірні дані або користувач не зареєстрований');
      return;
    }
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, HomePage.route);
    if (auth.offline) {
      _show('Працюємо офлайн, дані можуть бути застарілі');
    }
  }

  void _show(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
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
          FormCard(
            child: Column(
              children: [
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) => _validateFields(),
                  decoration: InputDecoration(
                    labelText: 'Пошта',
                    prefixIcon: const Icon(Icons.mail_outlined),
                    errorText: emailError,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  onChanged: (_) => _validateFields(),
                  decoration: InputDecoration(
                    labelText: 'Пароль',
                    prefixIcon: const Icon(Icons.lock_outline),
                    errorText: passwordError,
                  ),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: auth.loading ? 'Зачекайте...' : 'Увійти',
                  onPressed: () {
                    if (auth.loading) return;
                    _login();
                  },
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: auth.loading
                      ? null
                      : () => Navigator.pushNamed(context, RegisterPage.route),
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
