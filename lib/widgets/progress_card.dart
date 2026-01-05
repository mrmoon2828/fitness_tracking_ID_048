import 'package:flutter/material.dart';

class ProgressCard extends StatelessWidget {
  final String title;
  final int current;
  final int goal;
  final String unit;
  final VoidCallback? onTap;

  const ProgressCard({
    super.key,
    required this.title,
    required this.current,
    required this.goal,
    required this.unit,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final progress = goal > 0 ? current / goal : 0.0;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: progress.clamp(0.0, 1.0)),
              const SizedBox(height: 8),
              Text('$current / $goal $unit'),
            ],
          ),
        ),
      ),
    );
  }
}
