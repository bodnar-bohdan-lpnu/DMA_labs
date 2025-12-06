import 'package:flutter/material.dart';

import '../../models/action_item.dart';
import '../../models/telemetry_reading.dart';
import '../../models/user_profile.dart';
import '../../widgets/app_shell.dart';
import '../profile/profile_page.dart';
import 'widgets/history_list.dart';
import 'widgets/metrics_grid.dart';
import 'widgets/quick_actions.dart';

class HomeView extends StatelessWidget {
  const HomeView({
    required this.user,
    required this.online,
    required this.reading,
    required this.actions,
    required this.onWater,
    required this.onAddNote,
    required this.onEdit,
    required this.onDelete,
    required this.onFlashToggle,
    super.key,
  });

  final UserProfile? user;
  final bool online;
  final TelemetryReading reading;
  final List<ActionItem> actions;
  final VoidCallback onWater;
  final VoidCallback onAddNote;
  final void Function(ActionItem) onEdit;
  final void Function(ActionItem) onDelete;
  final VoidCallback onFlashToggle;

  @override
  Widget build(BuildContext context) {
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
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onLongPress: onFlashToggle,
                      child: Text(
                        'Привіт, ${user?.name ?? 'садівнику'}!',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Слідкуй за показниками і керуй вазонком у пару тапів.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(online ? 'Онлайн' : 'Офлайн'),
                backgroundColor: online
                    ? const Color(0xFFE0F7EF)
                    : Colors.red[100],
              ),
            ],
          ),
          const SizedBox(height: 20),
          MetricsGrid(reading: reading),
          const SizedBox(height: 16),
          QuickActionsCard(onWater: onWater, onAddNote: onAddNote),
          const SizedBox(height: 14),
          HistoryList(items: actions, onEdit: onEdit, onDelete: onDelete),
        ],
      ),
    );
  }
}
