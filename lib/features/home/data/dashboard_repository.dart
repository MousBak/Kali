import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kali_app/core/network/api_client.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final client = ref.read(apiClientProvider);
  return DashboardRepository(client);
});

class DashboardRepository {
  final ApiClient _client;
  DashboardRepository(this._client);

  Future<Map<String, dynamic>> getWeeklyBanking(DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    try {
      final response = await _client.get('/banking/week/$dateStr');
      return Map<String, dynamic>.from(response.data as Map);
    } catch (e) {
      // Fallback for demo if backend not up yet (prevent crash)
      return {
        "remaining_total": 0,
        "weekly_budget_kcal": 14000,
        "social_bonus_kcal": 0
      };
    }
  }

  Future<Map<String, dynamic>> getDailyLog(DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    try {
      final response = await _client.get('/logs/day/$dateStr');
      return Map<String, dynamic>.from(response.data as Map);
    } catch (e) {
      return {"total_calories": 0, "meals": []};
    }
  }
}
