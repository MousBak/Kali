import 'package:flutter/material.dart';
import 'package:kali_app/core/constants/app_dimensions.dart';
import 'package:kali_app/widgets/kali_card.dart';
import 'package:kali_app/widgets/kali_buttons.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class WeeklyBankingScreen extends StatelessWidget {
  const WeeklyBankingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(title: const Text("Weekly Banking")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Your Calorie Bank",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.l),
              
              KaliCard(
                color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.2),
                child: Column(
                  children: [
                    Text("Saved This Week", style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      "+850 kcal",
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text("Available for Weekend Cheat Meal! 🍕", style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              
              const SizedBox(height: AppSpacing.xl),
              Text("Last 7 Days", style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.m),
              
              // Bar Chart Mock
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _DayBar("Mon", 2200, 2400),
                  _DayBar("Tue", 2100, 2400),
                  _DayBar("Wed", 2450, 2400, isOver: true),
                  _DayBar("Thu", 2000, 2400),
                  _DayBar("Fri", 2300, 2400),
                  _DayBar("Sat", 0, 2400, isFuture: true),
                  _DayBar("Sun", 0, 2400, isFuture: true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  final String day;
  final double value;
  final double target;
  final bool isOver;
  final bool isFuture;

  const _DayBar(this.day, this.value, this.target, {this.isOver = false, this.isFuture = false});

  @override
  Widget build(BuildContext context) {
    final heightFactor = isFuture ? 0.1 : (value / 3000).clamp(0.0, 1.0);
    
    return Column(
      children: [
        Container(
          width: 24,
          height: 150 * heightFactor,
          decoration: BoxDecoration(
            color: isFuture 
                ? Colors.grey.withOpacity(0.2) 
                : (isOver ? Colors.red : Theme.of(context).colorScheme.primary),
            borderRadius: BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4)),
          ),
        ),
        const SizedBox(height: 8),
        Text(day, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
