import 'package:flutter/material.dart';

import '../../../widgets/primary_button.dart';

class QuickActionsCard extends StatelessWidget {
  const QuickActionsCard({
    required this.onWater,
    required this.onAddNote,
    super.key,
  });

  final VoidCallback onWater;
  final VoidCallback onAddNote;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Полити зараз',
                  icon: Icons.water,
                  onPressed: onWater,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  label: 'Додати запис',
                  icon: Icons.edit_note,
                  onPressed: onAddNote,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
