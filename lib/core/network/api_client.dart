// ========================
// KALI — API Client (Dio)
// ========================
import 'package:dio/dio.dart';

class ApiClient {
  static const String baseUrl = 'http://localhost:8000/api/v1';
  
  late final Dio dio;
  String? _accessToken;
  String? _refreshToken;

  ApiClient() {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));

    // Intercepteur pour JWT
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_accessToken != null) {
          options.headers['Authorization'] = 'Bearer $_accessToken';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401 && _refreshToken != null) {
          try {
            await _refreshAccessToken();
            final retryResponse = await dio.fetch(error.requestOptions);
            return handler.resolve(retryResponse);
          } catch (_) {
            return handler.next(error);
          }
        }
        return handler.next(error);
      },
    ));
  }

  void setTokens(String access, String refresh) {
    _accessToken = access;
    _refreshToken = refresh;
  }

  void clearTokens() {
    _accessToken = null;
    _refreshToken = null;
  }

  Future<void> _refreshAccessToken() async {
    final response = await Dio().post(
      '$baseUrl/auth/refresh',
      data: {'refresh_token': _refreshToken},
    );
    _accessToken = response.data['access_token'];
    _refreshToken = response.data['refresh_token'];
  }

  // ── Auth ──
  Future<Map<String, dynamic>> register(String email, String password, {String? name}) async {
    final response = await dio.post('/auth/register', data: {
      'email': email, 'password': password, 'display_name': name,
    });
    setTokens(response.data['access_token'], response.data['refresh_token']);
    return response.data;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await dio.post('/auth/login', data: {
      'email': email, 'password': password,
    });
    setTokens(response.data['access_token'], response.data['refresh_token']);
    return response.data;
  }

  // ── User ──
  Future<Map<String, dynamic>> getProfile() async {
    final response = await dio.get('/me');
    return response.data;
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final response = await dio.put('/me', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> setGoals(Map<String, dynamic> goals) async {
    final response = await dio.post('/goals/set', data: goals);
    return response.data;
  }

  // ── Meals ──
  Future<Map<String, dynamic>> logMeal(Map<String, dynamic> meal) async {
    final response = await dio.post('/logs/meal', data: meal);
    return response.data;
  }

  Future<Map<String, dynamic>> getDayLogs(String date) async {
    final response = await dio.get('/logs/day', queryParameters: {'date': date});
    return response.data;
  }

  Future<List<dynamic>> searchFoods(String query, {String lang = 'fr'}) async {
    final response = await dio.get('/logs/search', queryParameters: {'q': query, 'lang': lang});
    return response.data;
  }

  Future<List<dynamic>> getFavorites() async {
    final response = await dio.get('/logs/favorites');
    return response.data;
  }

  Future<Map<String, dynamic>> addFavorite(Map<String, dynamic> favorite) async {
    final response = await dio.post('/logs/favorites', data: favorite);
    return response.data;
  }

  Future<void> deleteFavorite(String favId) async {
    await dio.delete('/logs/favorites/$favId');
  }

  Future<List<dynamic>> getRecents() async {
    final response = await dio.get('/logs/recents', queryParameters: {'limit': 15});
    return response.data;
  }

  // ── Banking ──
  Future<Map<String, dynamic>> getWeeklySummary({String? week}) async {
    final response = await dio.get('/bank/summary', queryParameters: week != null ? {'week': week} : null);
    return response.data;
  }

  // ── Vision ──
  Future<Map<String, dynamic>> analyzeImage(List<int> imageBytes, {String context = 'market_lens'}) async {
    final formData = FormData.fromMap({
      'image': MultipartFile.fromBytes(imageBytes, filename: 'photo.jpg'),
      'context': context,
    });
    final response = await dio.post('/vision/analyze', data: formData);
    return response.data;
  }

  // ── Coach ──
  Future<List<dynamic>> getRecipes(List<String> ingredients, String dualMode) async {
    final response = await dio.post('/coach/recipe-from-ingredients', data: {
      'ingredients': ingredients, 'dual_mode': dualMode,
    });
    return response.data;
  }
}
