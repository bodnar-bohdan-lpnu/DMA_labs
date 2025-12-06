import 'package:flutter/material.dart';

import '../../../models/telemetry_reading.dart';
import '../../../widgets/metric_card.dart';

class MetricsGrid extends StatelessWidget {
  const MetricsGrid({required this.reading, super.key});

  final TelemetryReading reading;

  @override
  Widget build(BuildContext context) {
    final metrics = [
      MetricCard(
        title: 'Вологість ґрунту',
        value: reading.humidity.toStringAsFixed(0),
        unit: '%',
        icon: Icons.water_drop_outlined,
      ),
      MetricCard(
        title: 'Температура',
        value: reading.temperature.toStringAsFixed(1),
        unit: '°C',
        icon: Icons.thermostat_outlined,
      ),
    ];
    return LayoutBuilder(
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
    );
  }
}
