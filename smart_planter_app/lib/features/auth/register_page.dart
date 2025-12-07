import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/auth_controller.dart';
import '../../utils/validators.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/form_card.dart';
import '../../widgets/primary_button.dart';
import '../home/home_page.dart';
import 'login_page.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  static const String route = '/register';

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  late final TextEditingController nameController = TextEditingController();
  late final TextEditingController emailController = TextEditingController();
  late final TextEditingController passwordController = TextEditingController();
  String? nameError;
  String? emailError;
  String? passwordError;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _validateFields() {
    setState(() {
      nameError = validateName(nameController.text);
      emailError = validateEmail(emailController.text);
      passwordError = validatePassword(passwordController.text);
    });
  }

  bool _hasInputErrors() {
    _validateFields();
    return nameError != null || emailError != null || passwordError != null;
  }

  Future<void> _submit() async {
    if (_hasInputErrors()) return;
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final authCtrl = ref.read(authControllerProvider.notifier);
    final success = await authCtrl.register(name, email, password);
    final auth = ref.read(authControllerProvider);
    if (!success) {
      _show(auth.error ?? 'Не вдалося зареєструватися');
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
    final auth = ref.watch(authControllerProvider);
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
                    onChanged: (_) => _validateFields(),
                    decoration: InputDecoration(
                      labelText: 'Ім’я',
                      prefixIcon: const Icon(Icons.person_outline),
                      errorText: nameError,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (_) => _validateFields(),
                    decoration: InputDecoration(
                      labelText: 'Пошта',
                      prefixIcon: const Icon(Icons.mail_outline),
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
                    label: auth.loading ? 'Зачекайте...' : 'Зареєструватися',
                    onPressed: () {
                      if (auth.loading) return;
                      _submit();
                    },
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: auth.loading
                        ? null
                        : () => Navigator.popAndPushNamed(
                            context,
                            LoginPage.route,
                          ),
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
