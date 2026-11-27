import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kali_app/core/network/api_client.dart';
import 'package:kali_app/core/storage/secure_storage.dart';
import 'package:dio/dio.dart';

// Service to handle Auth API calls
class AuthService {
  final ApiClient _client;
  final AuthRepository _authRepo;

  AuthService(this._client, this._authRepo);

  Future<void> register(String email, String password) async {
    try {
      final res = await _client.post('/auth/register', data: {
        'email': email,
        'password': password,
      });
      await _saveSession(res.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      // Login uses OAuth2 form data generally, but our backend currently accepts JSON in models? 
      // Wait, backend uses OAuth2PasswordRequestForm which expects form-data 'username'/'password'
      
      final formData = FormData.fromMap({
        'username': email,
        'password': password,
      });
      
      final res = await _client.post('/auth/login', data: formData);
      await _saveSession(res.data);
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> loginAnonymous() async {
    try {
      final res = await _client.post('/auth/anonymous');
      await _saveSession(res.data);
    } catch (e) {
      // Offline fallback? Or error
      rethrow; 
    }
  }
  
  Future<void> logout() async {
    await _authRepo.clearSession();
  }

  Future<void> _saveSession(Map<String, dynamic> data) async {
    final token = data['access_token'];
    // For MVP we assume token is good and maybe backend returns user object or ID inside
    // If not, we might need to decode token or call /me.
    // Our backend returns {access_token, token_type, user?}
    
    // If user object not in login response (often standard OAuth), we must fetch it.
    // But let's save token first.
    await _authRepo.saveSession(token, 'temp_id'); 
    
    // Now fetch real ID
    try {
        final me = await _client.get('/me'); // This will use the token we just saved? 
        // Wait, ApiClient reads from AuthRepo async. 
        // We just saved it, so next call should have it.
        final userId = me.data['id'];
        await _authRepo.saveSession(token, userId);
    } catch (e) {
        // If /me fails, we still have token
    }
  }
}

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    ref.read(apiClientProvider),
    ref.read(authRepositoryProvider),
  );
});
