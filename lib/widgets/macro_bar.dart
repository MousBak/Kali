import 'package:flutter/material.dart';

class MacroBar extends StatelessWidget {
  final double proteinGrams;
  final double carbsGrams;
  final double fatGrams;
  final double totalCalories;

  const MacroBar({
    super.key,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.totalCalories,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate percentages (approximate logic for UI demo)
    final pCal = proteinGrams * 4;
    final cCal = carbsGrams * 4;
    final fCal = fatGrams * 9;
    final total = pCal + cCal + fCal; // or specific total if provided separately

    final pFlex = (pCal / (total == 0 ? 1 : total) * 100).toInt();
    final cFlex = (cCal / (total == 0 ? 1 : total) * 100).toInt();
    final fFlex = (fCal / (total == 0 ? 1 : total) * 100).toInt();

    return Column(
      children: [
        SizedBox(
          height: 8,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Row(
              children: [
                Expanded(flex: pFlex > 0 ? pFlex : 1, child: Container(color: Colors.greenAccent)),
                Expanded(flex: cFlex > 0 ? cFlex : 1, child: Container(color: Colors.blueAccent)),
                Expanded(flex: fFlex > 0 ? fFlex : 1, child: Container(color: Colors.orangeAccent)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _MacroLabel("Protein", "${proteinGrams.toInt()}g", Colors.greenAccent),
            _MacroLabel("Carbs", "${carbsGrams.toInt()}g", Colors.blueAccent),
            _MacroLabel("Fat", "${fatGrams.toInt()}g", Colors.orangeAccent),
          ],
        ),
      ],
    );
  }
}

class _MacroLabel extends StatelessWidget {
  final String label;
  final String value;
  final Color dotColor;

  const _MacroLabel(this.label, this.value, this.dotColor);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text("$label: $value", style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
