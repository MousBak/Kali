import 'package:flutter/material.dart';

enum ConfidenceLevel { high, medium, low }

class ConfidenceBadge extends StatelessWidget {
  final ConfidenceLevel level;

  const ConfidenceBadge({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    IconData icon;

    switch (level) {
      case ConfidenceLevel.high:
        color = Colors.green;
        label = "High Confidence";
        icon = Icons.check_circle_rounded;
        break;
      case ConfidenceLevel.medium:
        color = Colors.orange;
        label = "Medium Confidence";
        icon = Icons.warning_amber_rounded;
        break;
      case ConfidenceLevel.low:
        color = Colors.red;
        label = "Low Confidence";
        icon = Icons.error_outline_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16), // Rounded-full aesthetics
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
