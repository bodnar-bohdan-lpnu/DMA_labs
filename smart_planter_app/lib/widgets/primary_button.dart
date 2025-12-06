import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      icon: icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
      onPressed: onPressed,
      label: Text(label),
      style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
    );
  }
}
