import 'package:flutter/material.dart';

class StatItem extends StatelessWidget {
  final String value;
  final String label;

  const StatItem(this.value, this.label, {
    super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(value,
             style: theme.textTheme.bodyMedium?.copyWith(
    fontWeight: FontWeight.bold,
    ),),
        const SizedBox(height: 4),
        Text(label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.grey
          ),),
      ],
    );
  }
}
