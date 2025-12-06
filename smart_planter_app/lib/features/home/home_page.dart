import 'package:flutter/material.dart';

import '../../widgets/app_shell.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/primary_button.dart';
import '../profile/profile_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const String route = '/home';

  @override
  Widget build(BuildContext context) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Привіт, садівнику!',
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x11000000),
                  blurRadius: 12,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Швидкі дії',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: 'Полити зараз',
                        icon: Icons.water,
                        onPressed: () => _showStub(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Історія',
                        icon: Icons.history,
                        onPressed: () => _showStub(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showStub(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Функція з’явиться в наступних лабах.')),
    );
  }
}
