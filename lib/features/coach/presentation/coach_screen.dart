import 'package:flutter/material.dart';
import 'package:kali_app/core/constants/app_dimensions.dart';
import 'package:kali_app/widgets/kali_card.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CoachScreen extends StatelessWidget {
  const CoachScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navCoach)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Today's Tips", style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.m),
              
              KaliCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 150,
                      width: double.infinity,
                      color: Colors.grey.withOpacity(0.2), // Image placeholder
                      child: const Center(child: Icon(Icons.image, size: 50)),
                    ),
                    const SizedBox(height: AppSpacing.m),
                    Text("Understanding Macros", style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    const Text("Why protein is essential for your recovery..."),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.m),
              KaliCard(
                child: ListTile(
                  leading: const Icon(Icons.local_fire_department, color: Colors.orange),
                  title: const Text("10-Minute HIIT"),
                  subtitle: const Text("Quick workout to boost metabolism"),
                  trailing: const Icon(Icons.play_arrow_rounded),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
