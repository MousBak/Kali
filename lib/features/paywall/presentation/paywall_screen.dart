import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kali_app/core/constants/app_dimensions.dart';
import 'package:kali_app/widgets/kali_buttons.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            children: [
              const Spacer(),
              Icon(Icons.stars_rounded, size: 80, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: AppSpacing.l),
              Text(
                l10n.paywallTitle,
                style: Theme.of(context).textTheme.displayMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.m),
              Text(
                l10n.paywallBenefits,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              KaliPrimaryButton(
                text: l10n.paywallButton,
                onPressed: () {
                  // Mock purchase
                  context.pop();
                },
              ),
              const SizedBox(height: AppSpacing.s),
              KaliGhostButton(
                text: l10n.paywallRestore,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
