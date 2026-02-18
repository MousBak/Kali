import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kali_app/core/constants/app_dimensions.dart';
import 'package:kali_app/core/providers/core_providers.dart';
import 'package:kali_app/widgets/kali_card.dart';
import 'package:kali_app/widgets/kali_buttons.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: SafeArea(
        child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: NetworkImage("https://i.pravatar.cc/150?img=12"), // Mock
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                Center(
                  child: Text(
                    "Alex Doe",
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: AppSpacing.l),
                
                Text(l10n.profileLanguage, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.s),
                KaliCard(
                  child: Column(
                    children: [
                      RadioListTile<String>(
                        title: const Text("English"),
                        value: 'en',
                        groupValue: currentLocale.languageCode,
                        onChanged: (val) {
                          ref.read(localeProvider.notifier).state = const Locale('en');
                        },
                      ),
                      RadioListTile<String>(
                        title: const Text("Français"),
                        value: 'fr',
                        groupValue: currentLocale.languageCode,
                        onChanged: (val) {
                          ref.read(localeProvider.notifier).state = const Locale('fr');
                        },
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: AppSpacing.l),
                
                Text(l10n.profileSubscription, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.s),
                KaliCard(
                  child: ListTile(
                    leading: const Icon(Icons.star, color: Colors.amber),
                    title: const Text("KALI+ Premium"),
                    subtitle: const Text("Active until Feb 2027"),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/paywall'),
                  ),
                ),
                
                 const SizedBox(height: AppSpacing.l),
                 
                 KaliSecondaryButton(
                   text: "Log Out",
                   onPressed: () {
                     // Log out logic
                     context.go('/onboarding');
                   },
                 ),
              ],
            ),
          ),
      ),
    );
  }
}
