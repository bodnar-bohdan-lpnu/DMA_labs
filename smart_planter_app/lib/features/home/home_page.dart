import 'package:flutter/material.dart';

import '../../app_dependencies.dart';
import '../../models/action_item.dart';
import '../../models/user_profile.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/metric_card.dart';
import '../profile/profile_page.dart';
import 'action_dialog.dart';
import 'widgets/history_list.dart';
import 'widgets/quick_actions.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static const String route = '/home';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final AppDependencies deps;
  UserProfile? user;
  final List<ActionItem> actions = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    deps = await AppDependencies.load();
    final savedActions = await deps.actionsRepository.fetchActions();
    final savedUser = await deps.authRepository.currentUser();
    if (!mounted) return;
    setState(() {
      user = savedUser;
      actions
        ..clear()
        ..addAll(savedActions);
      loading = false;
    });
  }

  Future<void> _addAction({ActionItem? existing}) async {
    final result = await showActionDialog(context, existing: existing);
    if (result == null) return;
    setState(() {
      if (existing != null) {
        final index = actions.indexWhere((a) => a.id == existing.id);
        if (index != -1) actions[index] = result;
      } else {
        actions.insert(0, result);
      }
    });
    await deps.actionsRepository.saveActions(actions);
  }

  Future<void> _delete(ActionItem item) async {
    setState(() => actions.removeWhere((e) => e.id == item.id));
    await deps.actionsRepository.saveActions(actions);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final metrics = [
      const MetricCard(
        title: 'Вологість ґрунту',
        value: '68',
        unit: '%',
        icon: Icons.water_drop_outlined,
      ),
      const MetricCard(
        title: 'Температура',
        value: '22.4',
        unit: '°C',
        icon: Icons.thermostat_outlined,
      ),
    ];
    return AppShell(
      topBar: AppBar(
        title: const Text('Головна'),
        actions: [
          IconButton(
            tooltip: 'Профіль',
            onPressed: () => Navigator.pushNamed(context, ProfilePage.route),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      child: ListView(
        children: [
          Text(
            'Привіт, ${user?.name ?? 'садівнику'}!',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'Слідкуй за показниками і керуй вазонком у пару тапів.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 600;
              return GridView.count(
                crossAxisCount: isWide ? 2 : 1,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: isWide ? 2.6 : 2.3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: metrics,
              );
            },
          ),
          const SizedBox(height: 16),
          QuickActionsCard(
            onWater: () => _addAction(),
            onAddNote: () => _addAction(existing: null),
          ),
          const SizedBox(height: 14),
          HistoryList(
            items: actions,
            onEdit: (item) => _addAction(existing: item),
            onDelete: _delete,
          ),
        ],
      ),
    );
  }
}
