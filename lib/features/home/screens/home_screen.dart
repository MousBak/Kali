// ========================
// KALI — Home Screen
// ========================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/kali_theme.dart';
import '../../../core/config/app_router.dart';
import '../providers/dashboard_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(dualModeProvider);
    final theme = Theme.of(context);
    final dashboardAsync = ref.watch(dashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                gradient: KaliColors.gradient(mode),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(child: Text('K', style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18,
              ))),
            ),
            const SizedBox(width: 10),
            Text('KALI', style: theme.textTheme.headlineSmall),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(mode == DualMode.light ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              ref.read(dualModeProvider.notifier).state =
                  mode == DualMode.light ? DualMode.dark : DualMode.light;
            },
          ),
        ],
      ),
      body: dashboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Erreur: $err')),
        data: (data) => RefreshIndicator(
          onRefresh: () async => ref.refresh(dashboardProvider),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Weekly Banking Card ──
                _WeeklyBankingCard(mode: mode, summary: data.weeklySummary),
                const SizedBox(height: 20),

                // ── Quick Actions ──
                Text('Actions rapides', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _QuickActionCard(
                      icon: Icons.camera_alt, label: 'Market\nLens',
                      gradient: KaliColors.gradient(mode),
                      onTap: () => context.go('/market-lens'),
                    )),
                    const SizedBox(width: 12),
                    Expanded(child: _QuickActionCard(
                      icon: Icons.restaurant, label: 'Ajouter\nRepas',
                      gradient: KaliColors.gradient(mode),
                      onTap: () => context.push('/add-meal'),
                    )),
                    const SizedBox(width: 12),
                    Expanded(child: _QuickActionCard(
                      icon: Icons.auto_awesome, label: 'Coach\nRecettes',
                      gradient: KaliColors.gradient(mode),
                      onTap: () => context.go('/coach'),
                    )),
                    const SizedBox(width: 12),
                    Expanded(child: _QuickActionCard(
                      icon: Icons.kitchen, label: 'Anti\nGaspi',
                      gradient: KaliColors.gradient(mode),
                      onTap: () => context.push('/fridge'),
                    )),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Today Summary ──
                Text('Aujourd\'hui', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 12),
                _TodaySummaryCard(mode: mode, totals: data.todayTotals),
                const SizedBox(height: 20),

                // ── Tips ──
                _TipCard(mode: mode),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WeeklyBankingCard extends StatelessWidget {
  final DualMode mode;
  final Map<String, dynamic> summary;
  const _WeeklyBankingCard({required this.mode, required this.summary});

  @override
  Widget build(BuildContext context) {
    final isLight = mode == DualMode.light;
    final remaining = summary['remaining_kcal'] ?? 0;
    final budget = summary['weekly_budget_kcal'] ?? 14000;
    final progress = 1 - (remaining / budget).clamp(0.0, 1.0);
    final bonus = summary['social_bonus_kcal'] ?? 0;
    final message = summary['bonus_message'] ?? "Continue comme ça !";

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: KaliColors.gradient(mode),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: KaliColors.primary(mode).withOpacity(0.3),
            blurRadius: 20, offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Budget Semaine', style: TextStyle(
                color: Colors.white.withOpacity(0.8), fontSize: 14, fontWeight: FontWeight.w500,
              )),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(isLight ? '🌿 LIGHT' : '🔥 DARK', style: const TextStyle(
                  color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600,
                )),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('${remaining.round()}', style: const TextStyle(
            color: Colors.white, fontSize: 36, fontWeight: FontWeight.w700,
          )),
          const Text('kcal restantes', style: TextStyle(
            color: Colors.white70, fontSize: 14,
          )),
          const SizedBox(height: 16),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Gradient gradient;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon, required this.label,
    required this.gradient, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              ShaderMask(
                shaderCallback: (bounds) => gradient.createShader(bounds),
                child: Icon(icon, size: 28, color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodaySummaryCard extends StatelessWidget {
  final DualMode mode;
  final Map<String, dynamic> totals;
  const _TodaySummaryCard({required this.mode, required this.totals});

  @override
  Widget build(BuildContext context) {
    // Valeurs réelles
    final cal = totals['calories']?.round() ?? 0;
    final prot = totals['protein_g']?.round() ?? 0;
    final carbs = totals['carbs_g']?.round() ?? 0;
    final fat = totals['fat_g']?.round() ?? 0;

    // Cibles (idéalement viendraient du UserProfile via un autre provider)
    // Pour l'instant on hardcode des valeurs "moyennes" ou on les récupère du dashboard si on les ajoutait
    const targetCal = 2000;
    const targetProt = 120;
    const targetCarbs = 200;
    const targetFat = 65;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _MacroCircle('Cal', '$cal', '$targetCal', KaliColors.primary(mode), cal / targetCal),
              _MacroCircle('Prot', '${prot}g', '${targetProt}g', const Color(0xFFEF4444), prot / targetProt),
              _MacroCircle('Gluc', '${carbs}g', '${targetCarbs}g', const Color(0xFFFBBF24), carbs / targetCarbs),
              _MacroCircle('Lip', '${fat}g', '${targetFat}g', const Color(0xFF60A5FA), fat / targetFat),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroCircle extends StatelessWidget {
  final String label, current, target;
  final Color color;
  final double percent;
  const _MacroCircle(this.label, this.current, this.target, this.color, [this.percent = 0.0]);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 56, height: 56,
          child: Stack(
            children: [
              CircularProgressIndicator(
                value: percent.clamp(0.0, 1.0),
                backgroundColor: color.withOpacity(0.15),
                valueColor: AlwaysStoppedAnimation(color),
                strokeWidth: 5,
              ),
              Center(child: Text(current, style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700, color: color,
              ))),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        Text('/ $target', style: TextStyle(fontSize: 10, color: Colors.grey[500])),
      ],
    );
  }
}

class _TipCard extends StatelessWidget {
  final DualMode mode;
  const _TipCard({required this.mode});

  @override
  Widget build(BuildContext context) {
    final isLight = mode == DualMode.light;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KaliColors.primary(mode).withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KaliColors.primary(mode).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Text(isLight ? '💡' : '⚡', style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Conseil du jour', style: TextStyle(
                  fontWeight: FontWeight.w600, color: KaliColors.primary(mode),
                )),
                const SizedBox(height: 4),
                Text(
                  isLight
                      ? 'Un bol de soupe en entrée augmente la satiété de 20%.'
                      : 'Ajoute 30g de beurre de cacahuète à ton shake pour +190 kcal facilement.',
                  style: TextStyle(fontSize: 13, color: KaliColors.textSecondary(mode)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
