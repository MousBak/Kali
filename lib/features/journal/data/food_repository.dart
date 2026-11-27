import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kali_app/core/network/api_client.dart';

final foodRepositoryProvider = Provider<FoodRepository>((ref) {
  final client = ref.read(apiClientProvider);
  return FoodRepository(client);
});

class FoodRepository {
  final ApiClient _client;
  FoodRepository(this._client);

  Future<List<Map<String, dynamic>>> searchFoods(String query) async {
    try {
      final response = await _client.get('/foods/search', queryParameters: {'q': query, 'locale': 'fr'});
      final List results = response.data;
      return results.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> getBarcode(String code) async {
    try {
      final response = await _client.get('/foods/barcode/$code');
      if (response.data is Map && (response.data as Map).containsKey('error')) return {};
      return Map<String, dynamic>.from(response.data as Map);
    } catch (e) {
      return {};
    }
  }

  Future<List<Map<String, dynamic>>> getRecents() async {
    try {
      final response = await _client.get('/foods/recents');
      final List results = response.data;
      return results.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getFavorites() async {
    try {
      final response = await _client.get('/foods/favorites');
      final List results = response.data;
      return results.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<String> toggleFavorite(Map<String, dynamic> food) async {
    try {
      // Ensure food always has a valid id
      final enriched = Map<String, dynamic>.from(food);
      if (enriched['id'] == null || enriched['id'].toString().isEmpty) {
        final name = enriched['name'] ?? enriched['food_label'] ?? 'unknown';
        enriched['id'] = 'manual_${name.toLowerCase().replaceAll(' ', '_')}';
      }
      final response = await _client.post('/foods/favorites', data: enriched);
      return response.data['status'] ?? 'toggled';
    } catch (e) {
      print('toggleFavorite error: $e');
      return 'error';
    }
  }

  Future<void> logMeal(DateTime date, Map<String, dynamic> mealData) async {
    final dateStr = date.toIso8601String().split('T')[0];
    await _client.post(
      '/logs/day/$dateStr/meals',
      data: mealData
    );
  }
}
