import 'package:flutter/material.dart';

import '../../app_dependencies.dart';
import '../../models/user_profile.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/primary_button.dart';
import '../auth/login_page.dart';
import 'info_row.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  static const String route = '/profile';

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final AppDependencies deps;
  UserProfile? user;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    deps = await AppDependencies.load();
    final stored = await deps.authRepository.currentUser();
    if (!mounted) return;
    setState(() {
      user = stored;
      loading = false;
    });
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Вийти?'),
        content: const Text('Сесія буде завершена.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Скасувати'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Вийти'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await deps.authRepository.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, LoginPage.route, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final profile = user;
    return AppShell(
      topBar: AppBar(title: const Text('Профіль')),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 32,
                backgroundColor: Color(0xFFE8F3F1),
                child: Icon(Icons.spa, color: Colors.black87, size: 28),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile?.name ?? 'Greenkeeper',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile?.email ?? 'demo@planter.app',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          const InfoRow(label: 'Локація', value: 'Кімната біля вікна'),
          const InfoRow(label: 'Тип рослини', value: 'Монстера'),
          const InfoRow(label: 'Режим поливу', value: 'Авто раз на 2 дні'),
          const Spacer(),
          PrimaryButton(
            label: 'Вийти',
            icon: Icons.exit_to_app,
            onPressed: _logout,
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
