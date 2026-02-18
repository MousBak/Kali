// KALI — Day Log Screen
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/kali_theme.dart';
import '../../../core/config/app_router.dart';

class DayLogScreen extends ConsumerWidget {
  const DayLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(dualModeProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal'),
        actions: [
          IconButton(icon: const Icon(Icons.calendar_today), onPressed: () {}),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Date selector
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: KaliColors.gradient(mode),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(Icons.chevron_left, color: Colors.white),
                Text("Aujourd'hui", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
                Icon(Icons.chevron_right, color: Colors.white),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _MealSlotCard(title: '☀️ Petit-déjeuner', calories: 0, mode: mode),
          const SizedBox(height: 12),
          _MealSlotCard(title: '🍽️ Déjeuner', calories: 0, mode: mode),
          const SizedBox(height: 12),
          _MealSlotCard(title: '🌙 Dîner', calories: 0, mode: mode),
          const SizedBox(height: 12),
          _MealSlotCard(title: '🍫 Snacks', calories: 0, mode: mode),
        ],
      ),
    );
  }
}

class _MealSlotCard extends StatelessWidget {
  final String title;
  final int calories;
  final DualMode mode;
  const _MealSlotCard({required this.title, required this.calories, required this.mode});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              Text('$calories kcal', style: TextStyle(color: KaliColors.primary(mode), fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton.icon(
              onPressed: () {},
              icon: Icon(Icons.add, color: KaliColors.primary(mode)),
              label: Text('Ajouter', style: TextStyle(color: KaliColors.primary(mode))),
            ),
          ),
        ],
      ),
    );
  }
}
