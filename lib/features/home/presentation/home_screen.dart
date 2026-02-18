import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kali_app/core/constants/app_dimensions.dart';
import 'package:kali_app/widgets/kali_card.dart';
import 'package:kali_app/widgets/macro_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Hello, Alex", // Mock
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        "Keep it up! 🔥 3 day streak",
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: const Icon(Icons.person, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.l),

              // Macro Summary Card
              KaliCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.dashboardRemaining, style: Theme.of(context).textTheme.titleMedium),
                        Text("1,250 / 2,400 kcal", style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.m),
                    // Macro Bar
                    const MacroBar(
                      proteinGrams: 110,
                      carbsGrams: 140,
                      fatGrams: 45,
                      totalCalories: 2400,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.m),

              // Quick Actions
              Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.camera_alt_rounded,
                      label: l10n.fridgeScanButton,
                      color: Colors.orange,
                      onTap: () {
                        // Navigate to Fridge Scan
                        // context.push('/fridge'); // TODO add route
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.qr_code_scanner_rounded,
                      label: l10n.logBarcode,
                      color: Colors.blue,
                      onTap: () {
                         // Navigate to Barcode Scan
                      },
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: AppSpacing.l),
              
              Text(l10n.logRecents, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.s),
              
              // Recent Meals Mock
              const _RecentMealTile(name: "Chicken Salad", kcal: 450, time: "12:30 PM"),
              const _RecentMealTile(name: "Protein Shake", kcal: 180, time: "10:00 AM"),
              const _RecentMealTile(name: "Oatmeal & Berries", kcal: 320, time: "08:00 AM"),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return KaliCard(
      onTap: onTap,
      color: color.withOpacity(0.1),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _RecentMealTile extends StatelessWidget {
  final String name;
  final int kcal;
  final String time;

  const _RecentMealTile({required this.name, required this.kcal, required this.time});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.restaurant, size: 20), // Placeholder icon
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(time),
      trailing: Text("$kcal kcal", style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}
