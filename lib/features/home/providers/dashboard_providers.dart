import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kali_app/features/home/data/dashboard_repository.dart';

// --- Models ---
class DashboardData {
  final Map<String, dynamic> weeklySummary; // {remaining, total, bonus}
  final Map<String, dynamic> todayTotals; // {calories, protein, carbs, fat}
  final List<dynamic> todayMeals; // List of meals

  const DashboardData({
    required this.weeklySummary,
    required this.todayTotals,
    required this.todayMeals,
  });
}

// --- Providers ---

final dashboardProvider = FutureProvider.autoDispose<DashboardData>((ref) async {
  final repository = ref.watch(dashboardRepositoryProvider);
  final today = DateTime.now();

  try {
    // 1. Fetch Weekly Banking (Calculated Backend)
    final banking = await repository.getWeeklyBanking(today);
    
    // 2. Fetch Today Log
    final logs = await repository.getDailyLog(today);
    
    return DashboardData(
      weeklySummary: {
        "remaining_kcal": banking["remaining_total"],
        "weekly_budget_kcal": banking["weekly_target"],
        "social_bonus_kcal": banking["activity_bonus_total"],
        "consumed_today": logs["total_calories"],
        "per_day_budget": banking["per_day_budget"] != null
            ? Map<String, dynamic>.from(banking["per_day_budget"] as Map)
            : <String, dynamic>{}
      },
      todayTotals: {
        "calories": logs["total_calories"],
        "protein_g": logs["total_protein"],
        "carbs_g": logs["total_carbs"],
        "fat_g": logs["total_fat"],
      },
      todayMeals: ((logs["meals"] as List?) ?? [])
          .map((m) => m is Map ? Map<String, dynamic>.from(m) : m)
          .toList(),
    );
  } catch (e) {
    // Return empty state if error
    return const DashboardData(
      weeklySummary: {"remaining_kcal": 0, "weekly_budget_kcal": 0},
      todayTotals: {},
      todayMeals: []
    );
  }
});
