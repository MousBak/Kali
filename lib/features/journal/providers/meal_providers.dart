import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../main.dart'; // Pour accéder à apiClientProvider s'il y est, sinon on le crée ici ou on l'importe

// Provider global pour le client API (à déplacer dans core/providers si nécessaire)
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

// ── Search ──
final foodSearchProvider = FutureProvider.family<List<dynamic>, String>((ref, query) async {
  if (query.isEmpty) return [];
  final client = ref.watch(apiClientProvider);
  return client.searchFoods(query);
});

// ── Favorites ──
final favoriteFoodsProvider = FutureProvider<List<dynamic>>((ref) async {
  final client = ref.watch(apiClientProvider);
  return client.getFavorites();
});

// ── Recents ──
final recentFoodsProvider = FutureProvider<List<dynamic>>((ref) async {
  final client = ref.watch(apiClientProvider);
  return client.getRecents();
});

// ── Controller pour l'ajout de repas ──
final logMealControllerProvider = StateNotifierProvider<LogMealController, AsyncValue<void>>((ref) {
  return LogMealController(ref.watch(apiClientProvider), ref);
});

class LogMealController extends StateNotifier<AsyncValue<void>> {
  final ApiClient _client;
  final Ref _ref;

  LogMealController(this._client, this._ref) : super(const AsyncData(null));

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
    String source = "manual",
  }) async {
    state = const AsyncLoading();
    try {
      await _client.logMeal({
        "date": date.toIso8601String().split('T')[0],
        "meal_slot": mealSlot,
        "food_label": foodLabel,
        "portion_g": portionG,
        "calories": calories,
        "protein_g": protein,
        "carbs_g": carbs,
        "fat_g": fat,
        "food_ref_id": foodRefId,
        "source": source,
      });
      // Invalider les providers pour rafraîchir les UI (ex: dashboard, day log, recents)
      _ref.invalidate(recentFoodsProvider);
      // _ref.invalidate(dayLogProvider); // Si on l'avait créé
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> addFavorite(Map<String, dynamic> food) async {
    try {
        await _client.addFavorite({
            "food_label": food['label'] ?? food['food_label'], // Gérer formats différents
            "food_ref_id": food['id'] ?? food['food_ref_id'],
            "default_portion_g": 100.0, 
        });
        _ref.invalidate(favoriteFoodsProvider);
    } catch (e) {
        // Gérer l'erreur silencieusement ou via state
        print("Erreur ajout favori: $e");
    }
  }
}
