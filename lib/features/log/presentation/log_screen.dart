// ========================
// KALI — Log Screen (Journal de bord)
// ========================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kali_app/core/theme/kali_theme.dart';
import 'package:kali_app/core/providers/core_providers.dart';
import 'package:kali_app/features/home/providers/dashboard_providers.dart';
import 'package:kali_app/features/profile/providers/profile_provider.dart';

class LogScreen extends ConsumerStatefulWidget {
  const LogScreen({super.key});

  @override
  ConsumerState<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends ConsumerState<LogScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _selectedDate = DateTime.now();

  final _slots = [
    ('breakfast', '☀️', 'Petit-déj'),
    ('lunch', '🍽️', 'Déjeuner'),
    ('dinner', '🌙', 'Dîner'),
    ('snack', '🍫', 'Snack'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _slots.length, vsync: this);
    _tabController.addListener(() { if (!_tabController.indexIsChanging) setState(() {}); });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String get _dateLabel {
    final now = DateTime.now();
    final diff = now.difference(_selectedDate).inDays;
    if (diff == 0) return "Aujourd'hui";
    if (diff == 1) return 'Hier';
    final weekdays = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    final months = ['jan','fév','mar','avr','mai','juin','juil','août','sep','oct','nov','déc'];
    return '${weekdays[_selectedDate.weekday - 1]} ${_selectedDate.day} ${months[_selectedDate.month - 1]}';
  }

  void _changeDate(int delta) {
    final newDate = _selectedDate.add(Duration(days: delta));
    if (newDate.isAfter(DateTime.now())) return; // Can't go in future
    setState(() => _selectedDate = newDate);
    ref.invalidate(dashboardProvider);
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(dualModeProvider);
    final dashboardAsync = ref.watch(dashboardProvider);
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: KaliColors.background(mode),
      body: SafeArea(
        child: Column(children: [
          // ── Header ───────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            color: KaliColors.background(mode),
            child: Column(children: [
              // Title + date nav
              Row(children: [
                Text('Journal', style: GoogleFonts.outfit(
                  fontSize: 24, fontWeight: FontWeight.bold, color: KaliColors.text(mode),
                )),
                const Spacer(),
                // Date navigator
                Container(
                  decoration: BoxDecoration(
                    color: KaliColors.surface(mode),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: KaliColors.border),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                      onPressed: () => _changeDate(-1),
                      icon: Icon(Icons.chevron_left, color: KaliColors.text(mode), size: 20),
                      visualDensity: VisualDensity.compact,
                    ),
                    Text(_dateLabel, style: GoogleFonts.outfit(
                      fontSize: 14, fontWeight: FontWeight.w600, color: KaliColors.text(mode),
                    )),
                    IconButton(
                      onPressed: _selectedDate.day == DateTime.now().day ? null : () => _changeDate(1),
                      icon: Icon(Icons.chevron_right,
                        color: _selectedDate.day == DateTime.now().day
                          ? KaliColors.textSecondary(mode).withOpacity(0.3)
                          : KaliColors.text(mode),
                        size: 20,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ]),
                ),
              ]),
              const SizedBox(height: 12),

              // ── Daily Totals Summary ──────────────────────────────
              dashboardAsync.when(
                loading: () => _DailySummaryShimmer(mode: mode),
                error: (_, __) => const SizedBox.shrink(),
                data: (data) {
                  final profile = profileAsync.valueOrNull;
                  return _DailySummaryBar(
                    totals: data.todayTotals,
                    mode: mode,
                    targetCal: profile?.dailyCalories ?? 2000,
                    targetProt: profile?.proteinTarget ?? 150,
                    targetCarbs: profile?.carbTarget ?? 200,
                    targetFat: profile?.fatTarget ?? 65,
                  );
                },
              ),
              const SizedBox(height: 12),

              // ── Meal Tabs ─────────────────────────────────────────
              TabBar(
                controller: _tabController,
                isScrollable: true,
                indicatorColor: KaliColors.primary(mode),
                labelColor: KaliColors.primary(mode),
                unselectedLabelColor: KaliColors.textSecondary(mode),
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: Colors.transparent,
                tabs: _slots.map((s) => Tab(
                  child: Text('${s.$2} ${s.$3}', style: const TextStyle(fontSize: 13)),
                )).toList(),
              ),
            ]),
          ),

          // ── Tab Content ───────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _slots.map((s) => _MealSlotView(
                slot: s.$1,
                slotLabel: '${s.$2} ${s.$3}',
                mode: mode,
              )).toList(),
            ),
          ),
        ]),
      ),

      // ── FAB ───────────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/journal/add', extra: _slots[_tabController.index].$1),
        heroTag: 'log_fab',
        backgroundColor: KaliColors.primary(mode),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Ajouter', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

// ─── Daily Summary Bar ────────────────────────────────────────────────────────
class _DailySummaryBar extends StatelessWidget {
  final Map<String, dynamic> totals;
  final DualMode mode;
  final int targetCal;
  final int targetProt;
  final int targetCarbs;
  final int targetFat;
  const _DailySummaryBar({
    required this.totals,
    required this.mode,
    this.targetCal = 2000,
    this.targetProt = 150,
    this.targetCarbs = 200,
    this.targetFat = 65,
  });

  @override
  Widget build(BuildContext context) {
    final cal = (totals['calories'] as num?)?.round() ?? (totals['total_calories'] as num?)?.round() ?? 0;
    final prot = (totals['protein_g'] as num?)?.round() ?? (totals['total_protein'] as num?)?.round() ?? 0;
    final carbs = (totals['carbs_g'] as num?)?.round() ?? (totals['total_carbs'] as num?)?.round() ?? 0;
    final fat = (totals['fat_g'] as num?)?.round() ?? (totals['total_fat'] as num?)?.round() ?? 0;
    final target = targetCal;
    final progress = target > 0 ? (cal / target).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KaliColors.card(mode),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KaliColors.border.withOpacity(0.5)),
      ),
      child: Column(children: [
        // Calorie progress
        Row(children: [
          Text('$cal', style: GoogleFonts.outfit(
            fontSize: 28, fontWeight: FontWeight.bold, color: KaliColors.text(mode),
          )),
          Text(' / $target kcal', style: TextStyle(fontSize: 14, color: KaliColors.textSecondary(mode))),
          const Spacer(),
          Text('${target - cal > 0 ? target - cal : 0} restant',
            style: TextStyle(fontSize: 12, color: KaliColors.primary(mode), fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 8),
        // Progress bar
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: KaliColors.border,
            color: progress > 0.9 ? Colors.orange : KaliColors.primary(mode),
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 12),
        // Macros row with targets
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _MacroPill('P', '$prot/$targetProt g', Colors.blue, mode),
          _MacroPill('G', '$carbs/$targetCarbs g', Colors.orange, mode),
          _MacroPill('L', '$fat/$targetFat g', Colors.pink, mode),
        ]),
      ]),
    );
  }
}

class _MacroPill extends StatelessWidget {
  final String label, value;
  final Color color;
  final DualMode mode;
  const _MacroPill(this.label, this.value, this.color, this.mode);

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 10, height: 10,
        decoration: BoxDecoration(color: color.withOpacity(0.8), shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 10, color: KaliColors.textSecondary(mode))),
        Text(value, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: KaliColors.text(mode))),
      ]),
    ]);
  }
}

class _DailySummaryShimmer extends StatelessWidget {
  final DualMode mode;
  const _DailySummaryShimmer({required this.mode});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: KaliColors.card(mode),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}

// ─── Meal Slot View ───────────────────────────────────────────────────────────
class _MealSlotView extends ConsumerWidget {
  final String slot, slotLabel;
  final DualMode mode;
  const _MealSlotView({required this.slot, required this.slotLabel, required this.mode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardProvider);

    return dashboardAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Erreur: $err', style: const TextStyle(color: Colors.red))),
      data: (data) {
        final meals = data.todayMeals
          .where((m) {
            if (m is! Map) return false;
            final mealMap = Map<String, dynamic>.from(m);
            return (mealMap['meal_type'] as String? ?? 'snack').toLowerCase() == slot;
          })
          .map((m) => m is Map ? Map<String, dynamic>.from(m) : <String, dynamic>{})
          .toList();

        if (meals.isEmpty) {
          return _EmptySlot(slotLabel: slotLabel, slot: slot, mode: mode);
        }

        // Calculate slot totals
        final slotCal = meals.fold<double>(0, (sum, m) => sum + ((m['calories'] as num?)?.toDouble() ?? 0));

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          children: [
            // Slot total pill
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(children: [
                Text('$slotLabel', style: GoogleFonts.outfit(
                  fontSize: 16, fontWeight: FontWeight.w600, color: KaliColors.text(mode),
                )),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: KaliColors.primary(mode).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('${slotCal.round()} kcal total', style: TextStyle(
                    fontSize: 12, color: KaliColors.primary(mode), fontWeight: FontWeight.w600,
                  )),
                ),
              ]),
            ),
            ...meals.asMap().entries.map((e) => _MealTile(
              meal: e.value,
              index: e.key,
              mode: mode,
              onDelete: () async {
                final id = e.value['id'];
                if (id == null) return;
                final client = ref.read(apiClientProvider);
                try {
                  await client.delete('/logs/meals/$id');
                  ref.invalidate(dashboardProvider);
                } catch (_) {}
              },
            )),
          ],
        );
      },
    );
  }
}

// ─── Meal Tile ────────────────────────────────────────────────────────────────
class _MealTile extends StatelessWidget {
  final Map<String, dynamic> meal;
  final int index;
  final DualMode mode;
  final VoidCallback onDelete;

  const _MealTile({required this.meal, required this.index, required this.mode, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final name = meal['name'] ?? 'Repas';
    final cal = (meal['calories'] as num?)?.round() ?? 0;
    final prot = (meal['protein'] as num?)?.round() ?? 0;
    final carbs = (meal['carbs'] as num?)?.round() ?? 0;
    final fat = (meal['fat'] as num?)?.round() ?? 0;
    final qty = (meal['quantity'] as num?)?.round() ?? 100;
    final unit = meal['unit'] ?? 'g';

    // Emoji based on first letter
    final initials = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Dismissible(
      key: Key(meal['id']?.toString() ?? '$index'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.delete_outline, color: Colors.red),
          const SizedBox(height: 2),
          const Text('Supprimer', style: TextStyle(color: Colors.red, fontSize: 10)),
        ]),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: KaliColors.card(mode),
            title: Text('Supprimer', style: TextStyle(color: KaliColors.text(mode))),
            content: Text('Supprimer "$name" ?', style: TextStyle(color: KaliColors.textSecondary(mode))),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: KaliColors.card(mode),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: KaliColors.border.withOpacity(0.5)),
        ),
        child: Row(children: [
          // Initials avatar
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              gradient: KaliColors.gradient(mode),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(child: Text(initials, style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16,
            ))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: GoogleFonts.outfit(
              fontSize: 14, fontWeight: FontWeight.w600, color: KaliColors.text(mode),
            ), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            Text('$qty $unit  •  P:$prot g  G:$carbs g  L:$fat g',
              style: TextStyle(fontSize: 11, color: KaliColors.textSecondary(mode))),
          ])),
          // Cal badge
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('$cal', style: GoogleFonts.outfit(
              fontSize: 17, fontWeight: FontWeight.bold, color: KaliColors.primary(mode),
            )),
            Text('kcal', style: TextStyle(fontSize: 10, color: KaliColors.textSecondary(mode))),
          ]),
        ]),
      ),
    );
  }
}

// ─── Empty Slot ───────────────────────────────────────────────────────────────
class _EmptySlot extends StatelessWidget {
  final String slotLabel, slot;
  final DualMode mode;
  const _EmptySlot({required this.slotLabel, required this.slot, required this.mode});

  @override
  Widget build(BuildContext context) {
    const emojis = {'breakfast': '🥐', 'lunch': '🥗', 'dinner': '🍜', 'snack': '🍎'};
    return Center(child: Padding(
      padding: const EdgeInsets.all(40),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(emojis[slot] ?? '🍽️', style: const TextStyle(fontSize: 56)),
        const SizedBox(height: 16),
        Text('Aucun repas pour $slotLabel', style: GoogleFonts.outfit(
          fontSize: 17, fontWeight: FontWeight.w600, color: KaliColors.text(mode),
        ), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text('Appuyez sur + pour ajouter un aliment', style: TextStyle(
          fontSize: 13, color: KaliColors.textSecondary(mode),
        ), textAlign: TextAlign.center),
      ]),
    ));
  }
}
