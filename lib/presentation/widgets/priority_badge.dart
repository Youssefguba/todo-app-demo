import 'package:flutter/material.dart';
import '../../domain/entities/enums.dart';

class PriorityBadge extends StatelessWidget {
  final Priority priority;
  const PriorityBadge({super.key, required this.priority});

  static Color colorFor(Priority p, ColorScheme cs) {
    switch (p) {
      case Priority.none: return Colors.grey;
      case Priority.low: return Colors.blue;
      case Priority.medium: return Colors.amber;
      case Priority.high: return Colors.orange;
      case Priority.urgent: return Colors.red;
    }
  }

  static String labelFor(Priority p) {
    switch (p) {
      case Priority.none: return 'None';
      case Priority.low: return 'Low';
      case Priority.medium: return 'Medium';
      case Priority.high: return 'High';
      case Priority.urgent: return 'Urgent';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFor(priority, Theme.of(context).colorScheme);
    if (priority == Priority.none) return const SizedBox.shrink();
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
