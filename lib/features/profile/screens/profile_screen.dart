// KALI — Profile Screen
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/kali_theme.dart';
import '../../../core/config/app_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(dualModeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Avatar + name
          Center(child: Column(children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                gradient: KaliColors.gradient(mode),
                borderRadius: BorderRadius.circular(40),
              ),
              child: const Center(child: Text('K', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700))),
            ),
            const SizedBox(height: 12),
            const Text('Utilisateur KALI', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            Text(mode == DualMode.light ? '🌿 Mode LIGHT' : '🔥 Mode DARK',
              style: TextStyle(color: KaliColors.primary(mode), fontWeight: FontWeight.w500)),
          ])),
          const SizedBox(height: 24),
          _ProfileSection(title: 'Objectifs', children: [
            _ProfileTile(icon: Icons.flag, title: 'Mode', subtitle: mode == DualMode.light ? 'Perte de poids' : 'Prise de masse'),
            _ProfileTile(icon: Icons.local_fire_department, title: 'Calories', subtitle: '2000 kcal/jour'),
            _ProfileTile(icon: Icons.fitness_center, title: 'Macros', subtitle: 'P: 120g  G: 200g  L: 65g'),
          ]),
          const SizedBox(height: 16),
          _ProfileSection(title: 'Abonnement', children: [
            _ProfileTile(icon: Icons.star, title: 'KALI+', subtitle: 'Plan gratuit', trailing: ElevatedButton(
              onPressed: () {}, child: const Text('Passer à KALI+'),
            )),
          ]),
          const SizedBox(height: 16),
          _ProfileSection(title: 'Confidentialité', children: [
            _ProfileTile(icon: Icons.photo_camera, title: 'Stockage photos', subtitle: 'Désactivé (opt-in disponible)'),
            _ProfileTile(icon: Icons.download, title: 'Exporter mes données', subtitle: ''),
            _ProfileTile(icon: Icons.delete_forever, title: 'Supprimer mon compte', subtitle: '', isDestructive: true),
          ]),
        ],
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _ProfileSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
        ),
        child: Column(children: children),
      ),
    ]);
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Widget? trailing;
  final bool isDestructive;
  const _ProfileTile({required this.icon, required this.title, required this.subtitle,
    this.trailing, this.isDestructive = false});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : null),
      title: Text(title, style: TextStyle(color: isDestructive ? Colors.red : null)),
      subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
      trailing: trailing ?? const Icon(Icons.chevron_right),
    );
  }
}
