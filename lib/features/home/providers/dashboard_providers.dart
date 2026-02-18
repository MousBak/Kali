import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../main.dart'; // Pour apiClientProvider

// Modèle de données pour le dashboard
class DashboardData {
  final Map<String, dynamic> weeklySummary; // Budget, reste, bonus...
  final Map<String, dynamic> todayTotals;   // Calories, Prot, Gluc, Lipides du jour
  final List<dynamic> todayMeals;           // Liste des repas du jour

  DashboardData({
    required this.weeklySummary,
    required this.todayTotals,
    required this.todayMeals,
  });
}

// Provider qui charge toutes les données du dashboard
final dashboardProvider = FutureProvider<DashboardData>((ref) async {
  final client = ref.watch(apiClientProvider);

  // Appels parallèles pour optimiser le temps de chargement
  final results = await Future.wait([
    client.getWeeklySummary(),
    client.getDayLogs(DateTime.now().toIso8601String().split('T')[0]),
  ]);

  final weeklySummary = results[0] as Map<String, dynamic>;
  final dayLogs = results[1] as Map<String, dynamic>;

  return DashboardData(
    weeklySummary: weeklySummary,
    todayTotals: dayLogs['totals'] ?? {'calories': 0, 'protein_g': 0, 'carbs_g': 0, 'fat_g': 0},
    todayMeals: dayLogs['meals'] ?? [],
  );
});

// Pour forcer le rafraîchissement (ex: après ajout repas)
final refreshDashboardProvider = Provider((ref) {
  return () => ref.refresh(dashboardProvider);
});
