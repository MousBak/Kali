import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../main.dart'; // Pour apiClientProvider

// Controller : Gère la saisie des ingrédients et lance la recherche
class CoachController extends StateNotifier<List<String>> {
  CoachController() : super([]);

  void addIngredient(String ingredient) {
    if (ingredient.isNotEmpty && !state.contains(ingredient)) {
      state = [...state, ingredient];
    }
  }

  void removeIngredient(String ingredient) {
    state = state.where((i) => i != ingredient).toList();
  }

  void clear() {
    state = [];
  }
}

// Provider pour la liste d'ingrédients saisie
final ingredientsProvider = StateNotifierProvider<CoachController, List<String>>((ref) {
  return CoachController();
});

// Provider asynchrone pour générer les recettes
final recipesProvider = FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final ingredients = ref.watch(ingredientsProvider);
  if (ingredients.isEmpty) return [];

  final client = ref.watch(apiClientProvider);
  // Récupérer le mode utilisateur depuis un profil provider (à faire plus tard proprement) ou en attendant on suppose LIGHT par défaut
  // Idéalement on watch userProfileProvider pour avoir le dual_mode
  
  return client.getRecipes(ingredients, "light"); // TODO: Mettre le vrai mode utilisateur
});
