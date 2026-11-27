// ========================
// KALI — Home Screen
// ========================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kali_app/core/theme/kali_theme.dart';
import 'package:kali_app/core/providers/core_providers.dart';
import 'package:kali_app/core/router/app_router.dart';
import 'package:kali_app/features/home/providers/dashboard_providers.dart';
import 'package:kali_app/features/profile/providers/profile_provider.dart';
import 'package:kali_app/l10n/app_localizations.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final dashboardAsync = ref.watch(dashboardProvider);
    final mode = ref.watch(dualModeProvider);
    final profileAsync = ref.watch(userProfileProvider);

    const double kHPad = 20.0;

    // Dynamic greeting
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Bonjour' : hour < 18 ? 'Bon apr\u00e8s-midi' : 'Bonsoir';
    final firstName = profileAsync.valueOrNull?.name?.split(' ').first ?? 'Athl\u00e8te';
    final subGreeting = hour < 12
      ? 'C\'est parti pour la journ\u00e9e ! 🔥'
      : hour < 18 ? 'Continuez sur votre lanc\u00e9e ! 💪'
      : 'Belle session aujourd\'hui ! ⚡';

    return Scaffold(
      backgroundColor: KaliColors.background(mode),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.refresh(dashboardProvider);
            ref.refresh(userProfileProvider);
          },
          color: KaliColors.primary(mode),
          backgroundColor: KaliColors.surface(mode),
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                // ── Header ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: kHPad),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$greeting, ${firstName.toUpperCase()}',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w700, fontSize: 22, letterSpacing: -0.5,
                              color: KaliColors.text(mode),
                            ),
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                          ),
                          Text(subGreeting, style: GoogleFonts.plusJakartaSans(
                            color: KaliColors.textSecondary(mode), fontSize: 13,
                          )),
                        ],
                      )),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () => context.go('/profile'),
                        child: Container(
                          width: 42, height: 42,
                          decoration: BoxDecoration(
                            gradient: KaliColors.gradient(mode),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              firstName.isNotEmpty ? firstName[0].toUpperCase() : 'K',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ── Hero: Weekly Banking ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: kHPad),
                  child: dashboardAsync.when(
                    data: (data) => GestureDetector(
                      onTap: () => context.push('/weekly-banking'),
                      child: _WeeklyBankingHero(summary: data.weeklySummary, mode: mode),
                    ),
                    loading: () => _LoadingCard(height: 180, mode: mode),
                    error: (_, __) => _WeeklyBankingHero(summary: const {}, mode: mode),
                  ),
                ),
                const SizedBox(height: 24),

                // ── Today Performance (Protein Focus) ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: kHPad),
                  child: dashboardAsync.when(
                    data: (data) {
                      final profile = profileAsync.valueOrNull;
                      return _TodayPerformance(
                        totals: data.todayTotals,
                        mode: mode,
                        targetCal: profile?.dailyCalories.toDouble() ?? 2000.0,
                        targetProt: profile?.proteinTarget.toDouble() ?? 150.0,
                      );
                    },
                    loading: () => _LoadingCard(height: 100, mode: mode),
                    error: (_, __) => _TodayPerformance(totals: const {}, mode: mode),
                  ),
                ),
                const SizedBox(height: 24),

                // ── Quick Actions Grid (2x2) ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: kHPad),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Text('ACTIVITÉS RAPIDES', style: GoogleFonts.outfit(
                         fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: KaliColors.textSecondary(mode)
                      )),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _ActionCard(
                            icon: Icons.add, label: l10n.homeAddMeal,
                            onTap: () => context.push('/journal/add'),
                            color: KaliColors.primary(mode),
                            mode: mode,
                          )),
                          const SizedBox(width: 8),
                          Expanded(child: _ActionCard(
                            icon: Icons.qr_code_scanner, label: l10n.dashboardScan,
                            onTap: () => context.push('/journal/add'),
                            color: Colors.blueAccent,
                            mode: mode,
                          )),
                        ],
                      ),
                      const SizedBox(height: 8), // Reduced spacing
                      Row(
                        children: [
                          Expanded(child: _ActionCard(
                            icon: Icons.camera_alt_outlined, label: l10n.marketLensTitle, 
                            onTap: () => context.go('/home/market-lens'),
                            color: Colors.purpleAccent,
                            mode: mode,
                          )),
                          const SizedBox(width: 8), // Reduced spacing
                          Expanded(child: _ActionCard(
                            icon: Icons.kitchen_outlined, label: l10n.fridgeScanTitle, 
                            onTap: () => context.go('/home/fridge'),
                            color: Colors.tealAccent,
                            mode: mode,
                          )),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ── Recent Logs ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: kHPad),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('REPAS DU JOUR', style: GoogleFonts.outfit(
                            fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: KaliColors.textSecondary(mode)
                          )),
                          GestureDetector(
                            onTap: () => context.go('/log'),
                            child: Text('Voir tout', style: GoogleFonts.plusJakartaSans(color: KaliColors.primary(mode), fontSize: 12, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      dashboardAsync.when(
                        data: (data) => Column(
                          children: (_buildMealTiles(data.todayMeals, mode) ?? [Text(l10n.addMealNoResult, style: const TextStyle(color: Colors.white30))]),
                        ),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                // ── Coach Insight ──
                 Padding(
                  padding: const EdgeInsets.symmetric(horizontal: kHPad),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: KaliColors.surface(mode),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: KaliColors.border),
                    ),
                    child: Row(children: [
                      Icon(Icons.auto_awesome, color: KaliColors.primary(mode)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(
                        mode == DualMode.light
                          ? '🌿 Les protéines au petit-déj réduisent les envies de 30%.'
                          : '⚡ La récupération musculaire nécessite 1,6g de prot/kg/jour.',
                        style: GoogleFonts.plusJakartaSans(color: KaliColors.textSecondary(mode), fontSize: 13),
                      )),
                    ]),
                  ),
                 ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Changed to helper method to avoid type errors in list mapping
  List<Widget>? _buildMealTiles(List<dynamic> meals, DualMode mode) {
     if (meals.isEmpty) return null;
     return meals.take(3).map((e) {
       final mealMap = e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{};
       return _MealTile(meal: mealMap, mode: mode);
     }).toList();
  }
}

class _WeeklyBankingHero extends StatelessWidget {
  final Map<String, dynamic> summary;
  final DualMode mode;
  const _WeeklyBankingHero({required this.summary, required this.mode});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rawRemaining = summary['remaining_kcal'];
    final remaining = rawRemaining is num ? rawRemaining : (rawRemaining is String ? (int.tryParse(rawRemaining) ?? 1250) : 1250);
    // final budget = summary['weekly_budget_kcal'] ?? 14000;
    final rawBonus = summary['social_bonus_kcal'];
    final bonus = rawBonus is num ? rawBonus : 200;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: KaliColors.surface(mode),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: KaliColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.homeRemainingBudget.toUpperCase(), style: GoogleFonts.outfit(
                color: KaliColors.textSecondary(mode), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.0
              )),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F2937),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.weekend, size: 14, color: KaliColors.success),
                    const SizedBox(width: 4),
                    Text('+${bonus} buffer', style: const TextStyle(color: KaliColors.success, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('${remaining.round()}', style: GoogleFonts.outfit(
            fontSize: 48, fontWeight: FontWeight.w700, color: KaliColors.text(mode), height: 1.0
          )),
          Text('${l10n.dashboardRemaining} kcal', style: GoogleFonts.plusJakartaSans(color: KaliColors.textSecondary(mode), fontSize: 14)),
          
          const SizedBox(height: 16),
          // ── Mini Timeline ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: ['L','M','M','J','V','S','D'].asMap().entries.map((e) {
               final idx = e.key;
               final label = e.value;
               final isToday = idx == (DateTime.now().weekday - 1);
               final height = [20.0, 30.0, 15.0, 0.0, 0.0, 0.0, 0.0][idx];
               
               return Column(
                 children: [
                   Container(
                     width: 6,
                     height: 40,
                     alignment: Alignment.bottomCenter,
                     decoration: BoxDecoration(
                       color: const Color(0xFF27272A),
                       borderRadius: BorderRadius.circular(4),
                     ),
                     child: Container(
                       width: 6,
                       height: height,
                       decoration: BoxDecoration(
                         color: isToday ? KaliColors.primary(mode) : (height > 0 ? KaliColors.textSecondary(mode) : Colors.transparent),
                         borderRadius: BorderRadius.circular(4),
                       ),
                     ),
                   ),
                   const SizedBox(height: 6),
                   Text(label, style: TextStyle(
                     color: isToday ? KaliColors.primary(mode) : KaliColors.textSecondary(mode).withOpacity(0.5), 
                     fontSize: 10, fontWeight: FontWeight.w600
                    )),
                 ],
               );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            Text('Voir détails', style: TextStyle(
              fontSize: 11, color: KaliColors.textSecondary(mode),
            )),
            Icon(Icons.chevron_right, size: 14, color: KaliColors.textSecondary(mode)),
          ]),
        ],
      ),
    );
  }
}

class _TodayPerformance extends StatelessWidget {
  final Map<String, dynamic> totals;
  final DualMode mode;
  final double targetCal;
  final double targetProt;
  const _TodayPerformance({
    required this.totals,
    required this.mode,
    this.targetCal = 2000.0,
    this.targetProt = 150.0,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Safety check for nulls and types
    final rawProt = totals['protein_g'] ?? totals['protein'] ?? 0;
    final currentProt = (rawProt is num) ? rawProt.toDouble() : 0.0;
    
    final rawCal = totals['calories'] ?? totals['cal'] ?? 0;
    final currentCal = (rawCal is num) ? rawCal.toDouble() : 0.0;

    final protProgress = targetProt > 0 ? (currentProt / targetProt).clamp(0.0, 1.0) : 0.0;
    final calProgress = targetCal > 0 ? (currentCal / targetCal).clamp(0.0, 1.0) : 0.0;

    return Row(
      children: [
        // PROTEIN (Focus)
        Expanded(
          flex: 3,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: KaliColors.surface(mode),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KaliColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(l10n.dashboardProteins.toUpperCase(), style: GoogleFonts.outfit(color: KaliColors.textSecondary(mode), fontSize: 12, fontWeight: FontWeight.w700)),
                    Text('${currentProt.round()} / ${targetProt.round()}g', style: GoogleFonts.plusJakartaSans(color: KaliColors.text(mode), fontWeight: FontWeight.w600, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: protProgress,
                  backgroundColor: const Color(0xFF27272A),
                  color: KaliColors.primary(mode),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        // CALORIES (Mini)
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: KaliColors.surface(mode),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KaliColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.dashboardCalories.toUpperCase(), style: GoogleFonts.outfit(color: KaliColors.textSecondary(mode), fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('${currentCal.round()}', style: GoogleFonts.outfit(color: KaliColors.text(mode), fontSize: 20, fontWeight: FontWeight.w700)),
                // Tiny bar
                 const SizedBox(height: 6),
                 LinearProgressIndicator(
                  value: calProgress,
                  backgroundColor: const Color(0xFF27272A),
                  color: KaliColors.success, // Green for on track
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(2),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final DualMode mode;

  const _ActionCard({required this.icon, required this.label, required this.onTap, required this.color, required this.mode});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: KaliColors.surface(mode),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: KaliColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(label, style: GoogleFonts.plusJakartaSans(
              color: KaliColors.text(mode), fontSize: 13, fontWeight: FontWeight.w500
            )),
          ],
        ),
      ),
    );
  }
}

class _MealTile extends StatelessWidget {
  final Map<String, dynamic> meal;
  final DualMode mode;
  const _MealTile({required this.meal, required this.mode});

  @override
  Widget build(BuildContext context) {
    final label = meal['name'] ?? meal['food_label'] ?? 'Unknown';
    final cal = meal['calories'] ?? 0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: KaliColors.surface(mode),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.transparent), // Clean look
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF27272A),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.restaurant_menu, size: 18, color: KaliColors.textSecondary(mode)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, color: KaliColors.text(mode))),
                Text('${cal} kcal', style: GoogleFonts.plusJakartaSans(color: KaliColors.textSecondary(mode), fontSize: 12)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: KaliColors.textSecondary(mode), size: 16),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  final double height;
  final DualMode mode;
  const _LoadingCard({this.height = 100, required this.mode});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: KaliColors.surface(mode),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }
}
