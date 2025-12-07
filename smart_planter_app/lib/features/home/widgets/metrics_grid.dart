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
        final spacing = 12.0;
        final columns = isWide ? 3 : 2;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: metrics
              .map(
                (card) => SizedBox(
                  width: itemWidth,
                  child: card,
                ),
              )
              .toList(),
        );
      },
    );
  }
}
