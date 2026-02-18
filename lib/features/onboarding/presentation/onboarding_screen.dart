import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kali_app/core/constants/app_dimensions.dart';
import 'package:kali_app/widgets/kali_buttons.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.onboardingGoalTitle,
                style: Theme.of(context).textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxl),
              
              KaliPrimaryButton(
                text: l10n.goalLoseWeight,
                onPressed: () => context.go('/home'), // Simpler flow for MVP
              ),
              const SizedBox(height: AppSpacing.m),
              KaliSecondaryButton(
                text: l10n.goalMaintain,
                onPressed: () => context.go('/home'),
              ),
              const SizedBox(height: AppSpacing.m),
              KaliGhostButton(
                text: l10n.goalGainMuscle,
                onPressed: () => context.go('/home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
