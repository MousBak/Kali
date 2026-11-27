import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kali_app/features/journal/data/food_repository.dart';

// --- Providers ---

final foodSearchProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, query) async {
  if (query.length < 2) return [];
  final repository = ref.watch(foodRepositoryProvider);
  return await repository.searchFoods(query);
});

final barcodeProductProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, code) async {
  final repository = ref.read(foodRepositoryProvider);
  return await repository.getBarcode(code);
});

// Real providers connected to backend
final recentFoodsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(foodRepositoryProvider);
  return await repository.getRecents();
});

final favoriteFoodsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(foodRepositoryProvider);
  return await repository.getFavorites();
});

// Logs Controller
final logMealControllerProvider = StateNotifierProvider<LogMealController, AsyncValue<void>>((ref) {
  return LogMealController(ref.watch(foodRepositoryProvider));
});

class LogMealController extends StateNotifier<AsyncValue<void>> {
  final FoodRepository _repository;
  LogMealController(this._repository) : super(const AsyncValue.data(null));

  Future<void> logMeal({
    required DateTime date,
    required String mealSlot,
    required String foodLabel,
    required double portionG,
    required double calories,
    required double protein,
    required double carbs,
    required double fat,
    String? foodRefId,
  }) async {
    state = const AsyncValue.loading();
    try {
      final mealData = {
        "name": foodLabel,
        "quantity": portionG,
        "unit": "g",
        "calories": calories,
        "protein": protein,
        "carbs": carbs,
        "fat": fat,
        "meal_type": mealSlot,
        "source": "manual",
        "daily_log_id": 0 
      };
      
      await _repository.logMeal(date, mealData);
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
