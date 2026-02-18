// KALI — Fridge Anti-gaspi Screen
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/kali_theme.dart';
import '../../../core/config/app_router.dart';

class FridgeScreen extends ConsumerWidget {
  const FridgeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(dualModeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Frigo Anti-gaspi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: KaliColors.primary(mode).withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: KaliColors.primary(mode).withOpacity(0.2)),
              ),
              child: Column(children: [
                Icon(Icons.kitchen, size: 48, color: KaliColors.primary(mode)),
                const SizedBox(height: 12),
                const Text('Photographiez votre frigo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('KALI détectera les aliments et vous proposera\ndes recettes anti-gaspi',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: KaliColors.textSecondary(mode))),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Scanner le frigo'),
                ),
              ]),
            ),
            const SizedBox(height: 24),
            const Text('💰 Économies estimées', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: KaliColors.gradient(mode),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(children: [
                Text('~15€', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700)),
                SizedBox(width: 12),
                Expanded(child: Text('d\'économies potentielles\ncette semaine',
                  style: TextStyle(color: Colors.white70))),
              ]),
            ),
            const SizedBox(height: 24),
            const Text('🕐 À consommer bientôt', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('Scannez votre frigo pour voir les aliments urgents',
              style: TextStyle(color: KaliColors.textSecondary(mode))),
          ],
        ),
      ),
    );
  }
}
