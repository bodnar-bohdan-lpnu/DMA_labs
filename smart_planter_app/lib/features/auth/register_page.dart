import 'package:flutter/material.dart';

import '../../app_dependencies.dart';
import '../../utils/validators.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/form_card.dart';
import '../../widgets/primary_button.dart';
import '../home/home_page.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  static const String route = '/register';

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  late final TextEditingController nameController = TextEditingController();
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
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final validators = [
      validateName(name),
      validateEmail(email),
      validatePassword(password),
    ]..removeWhere((v) => v == null);
    if (validators.isNotEmpty) {
      _show(validators.first!);
      return;
    }
    try {
      await deps.authRepository.register(
        name: name,
        email: email,
        password: password,
      );
    } catch (err) {
      _show(err.toString());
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
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Новий акаунт',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Заповніть дані, щоб додати вазонок.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            FormCard(
              child: Column(
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Ім’я',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Пошта',
                      prefixIcon: Icon(Icons.mail_outline),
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
                  PrimaryButton(label: 'Зареєструватися', onPressed: _submit),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () =>
                        Navigator.popAndPushNamed(context, LoginPage.route),
                    child: const Text('Маю акаунт'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
