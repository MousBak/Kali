// KALI — Weekly Banking Screen
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kali_app/core/theme/kali_theme.dart';
import 'package:kali_app/core/providers/core_providers.dart';
import 'package:kali_app/features/home/providers/dashboard_providers.dart';

class WeeklyBankingScreen extends ConsumerWidget {
  const WeeklyBankingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(dualModeProvider);
    final dashboardAsync = ref.watch(dashboardProvider);

    return Scaffold(
      backgroundColor: KaliColors.background(mode),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(Icons.arrow_back_ios_new, color: KaliColors.text(mode), size: 18),
        ),
        title: Text('Budget Calorique', style: GoogleFonts.outfit(
          color: KaliColors.text(mode), fontWeight: FontWeight.bold,
        )),
      ),
      body: dashboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e', style: const TextStyle(color: Colors.red))),
        data: (data) => _BankingBody(summary: data.weeklySummary, mode: mode),
      ),
    );
  }
}

class _BankingBody extends StatelessWidget {
  final Map<String, dynamic> summary;
  final DualMode mode;
  const _BankingBody({required this.summary, required this.mode});

  @override
  Widget build(BuildContext context) {
    final remaining = (summary['remaining_kcal'] as num?)?.round() ?? 0;
    final weeklyTarget = (summary['weekly_budget_kcal'] as num?)?.round() ?? 14000;
    final dailyTarget = weeklyTarget ~/ 7;
    final rawBudget = summary['per_day_budget'];
    final perDayBudget = rawBudget is Map
        ? Map<String, dynamic>.from(rawBudget)
        : <String, dynamic>{};
    final bonus = (summary['social_bonus_kcal'] as num?)?.round() ?? 0;

    // Build 7-day data from per_day_budget
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final dayLabels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    final dayFull = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];

    final days = List.generate(7, (i) {
      final date = monday.add(Duration(days: i));
      final dateStr = date.toIso8601String().split('T').first;
      final budget = (perDayBudget[dateStr] as num?)?.toDouble() ?? dailyTarget.toDouble();
      final isPast = date.isBefore(DateTime(now.year, now.month, now.day));
      final isToday = date.day == now.day && date.month == now.month;
      return _DayData(
        label: dayLabels[i],
        fullName: dayFull[i],
        date: date,
        dateStr: dateStr,
        consumed: budget, // per_day_budget stores consumed for past days
        target: dailyTarget.toDouble(),
        isPast: isPast,
        isToday: isToday,
      );
    });

    // Status color
    final isPositive = remaining >= 0;
    final statusColor = isPositive ? KaliColors.success : KaliColors.limitExceeded;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ── Hero Card ────────────────────────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isPositive
                ? [const Color(0xFF064E3B), const Color(0xFF065F46)]
                : [const Color(0xFF7F1D1D), const Color(0xFF991B1B)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(
                isPositive ? Icons.savings_outlined : Icons.warning_amber_rounded,
                color: statusColor, size: 20,
              ),
              const SizedBox(width: 8),
              Text('SOLDE SEMAINE', style: GoogleFonts.outfit(
                color: statusColor, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1,
              )),
            ]),
            const SizedBox(height: 8),
            Text(
              '${isPositive ? "+" : ""}$remaining kcal',
              style: GoogleFonts.outfit(
                fontSize: 44, fontWeight: FontWeight.w800,
                color: Colors.white, height: 1.0,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isPositive
                ? 'Vous pouvez vous faire plaisir ce week-end 🎉'
                : 'Restez vigilant sur les prochains repas',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            if (bonus > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.fitness_center, color: KaliColors.success, size: 14),
                  const SizedBox(width: 6),
                  Text('+$bonus kcal bonus sport', style: const TextStyle(
                    color: KaliColors.success, fontSize: 12, fontWeight: FontWeight.w600,
                  )),
                ]),
              ),
            ],
          ]),
        ),

        const SizedBox(height: 24),

        // ── Weekly Stats Row ──────────────────────────────────────────────────
        Row(children: [
          _StatCard('Objectif/j', '${dailyTarget.toString()} kcal', Icons.flag_outlined, mode),
          const SizedBox(width: 12),
          _StatCard('Objectif semaine', '${weeklyTarget.toString()} kcal', Icons.calendar_today_outlined, mode),
        ]),

        const SizedBox(height: 24),

        // ── 7-Day Bar Chart ───────────────────────────────────────────────────
        Text('CETTE SEMAINE', style: GoogleFonts.outfit(
          fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1,
          color: KaliColors.textSecondary(mode),
        )),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: KaliColors.surface(mode),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: KaliColors.border.withOpacity(0.5)),
          ),
          child: Column(children: [
            // Bar chart
            SizedBox(
              height: 120,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: days.map((d) => _DayBar(day: d, mode: mode)).toList(),
              ),
            ),
            const SizedBox(height: 12),
            // Legend
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _Legend(color: KaliColors.primary(mode), label: "Aujourd'hui"),
              const SizedBox(width: 16),
              _Legend(color: KaliColors.success, label: 'Dans les clous'),
              const SizedBox(width: 16),
              _Legend(color: KaliColors.limitExceeded.withOpacity(0.7), label: 'Dépassé'),
            ]),
          ]),
        ),

        const SizedBox(height: 24),

        // ── Day Detail List ───────────────────────────────────────────────────
        Text('DÉTAIL PAR JOUR', style: GoogleFonts.outfit(
          fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1,
          color: KaliColors.textSecondary(mode),
        )),
        const SizedBox(height: 12),
        ...days.map((d) => _DayRow(day: d, target: dailyTarget.toDouble(), mode: mode)),
      ]),
    );
  }
}

// ─── Day Data Model ───────────────────────────────────────────────────────────
class _DayData {
  final String label, fullName, dateStr;
  final DateTime date;
  final double consumed, target;
  final bool isPast, isToday;
  const _DayData({
    required this.label, required this.fullName, required this.date,
    required this.dateStr, required this.consumed, required this.target,
    required this.isPast, required this.isToday,
  });
  double get progress => consumed > 0 ? (consumed / target).clamp(0.0, 1.5) : 0;
  bool get isOver => consumed > target * 1.05;
}

// ─── Bar Chart Item ───────────────────────────────────────────────────────────
class _DayBar extends StatelessWidget {
  final _DayData day;
  final DualMode mode;
  const _DayBar({required this.day, required this.mode});

  @override
  Widget build(BuildContext context) {
    const maxH = 80.0; // reduced from 90 to give room for the dot
    final barH = (day.progress * maxH).clamp(2.0, maxH);
    final isFuture = !day.isPast && !day.isToday;

    Color barColor;
    if (day.isToday) barColor = KaliColors.primary(mode);
    else if (isFuture) barColor = KaliColors.border;
    else if (day.isOver) barColor = KaliColors.limitExceeded.withOpacity(0.7);
    else barColor = KaliColors.success.withOpacity(0.8);

    return Column(mainAxisAlignment: MainAxisAlignment.end, children: [
      SizedBox(
        height: 12, // reserved space for the dot
        child: day.isToday
          ? Center(child: Container(
              width: 4, height: 4,
              decoration: BoxDecoration(color: KaliColors.primary(mode), shape: BoxShape.circle),
            ))
          : const SizedBox.shrink(),
      ),
      SizedBox(
        width: 26,
        height: maxH,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            width: 26, height: isFuture ? 4 : barH,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text(day.label, style: GoogleFonts.outfit(
        fontSize: 11, fontWeight: day.isToday ? FontWeight.bold : FontWeight.w500,
        color: day.isToday ? KaliColors.primary(mode) : KaliColors.textSecondary(mode),
      )),
    ]);
  }
}

// ─── Day Row ──────────────────────────────────────────────────────────────────
class _DayRow extends StatelessWidget {
  final _DayData day;
  final double target;
  final DualMode mode;
  const _DayRow({required this.day, required this.target, required this.mode});

  @override
  Widget build(BuildContext context) {
    final isFuture = !day.isPast && !day.isToday;
    final diff = day.consumed - target;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: day.isToday
          ? KaliColors.primary(mode).withOpacity(0.08)
          : KaliColors.surface(mode),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: day.isToday ? KaliColors.primary(mode).withOpacity(0.3) : KaliColors.border.withOpacity(0.4),
        ),
      ),
      child: Row(children: [
        // Day label
        SizedBox(
          width: 80,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(day.fullName, style: GoogleFonts.outfit(
              fontSize: 13, fontWeight: day.isToday ? FontWeight.bold : FontWeight.w500,
              color: day.isToday ? KaliColors.primary(mode) : KaliColors.text(mode),
            )),
            if (day.isToday)
              Text("Aujourd'hui", style: TextStyle(fontSize: 10, color: KaliColors.primary(mode))),
          ]),
        ),
        // Progress bar
        Expanded(child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: isFuture ? 0 : day.progress.clamp(0.0, 1.0),
            backgroundColor: KaliColors.border,
            color: day.isToday
              ? KaliColors.primary(mode)
              : day.isOver ? KaliColors.limitExceeded : KaliColors.success,
            minHeight: 6,
          ),
        )),
        const SizedBox(width: 12),
        // Value
        SizedBox(
          width: 72,
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(
              isFuture ? '---' : '${day.consumed.round()} kcal',
              style: GoogleFonts.outfit(
                fontSize: 12, fontWeight: FontWeight.w600,
                color: isFuture ? KaliColors.textSecondary(mode) : KaliColors.text(mode),
              ),
            ),
            if (!isFuture && day.consumed > 0)
              Text(
                '${diff >= 0 ? "+" : ""}${diff.round()}',
                style: TextStyle(
                  fontSize: 10,
                  color: day.isOver ? KaliColors.limitExceeded : KaliColors.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

// ─── Stat Card ────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final DualMode mode;
  const _StatCard(this.label, this.value, this.icon, this.mode);

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KaliColors.surface(mode),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: KaliColors.border.withOpacity(0.5)),
      ),
      child: Row(children: [
        Icon(icon, color: KaliColors.primary(mode), size: 18),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(fontSize: 10, color: KaliColors.textSecondary(mode))),
          Text(value, style: GoogleFonts.outfit(
            fontSize: 13, fontWeight: FontWeight.bold, color: KaliColors.text(mode),
          )),
        ])),
      ]),
    ));
  }
}

// ─── Legend Item ──────────────────────────────────────────────────────────────
class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
    ]);
  }
}
