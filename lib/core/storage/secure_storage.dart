import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

class AuthRepository {
  final FlutterSecureStorage _storage;
  static const _keyToken = 'auth_token';
  static const _keyUserId = 'user_id';
  // Also store user preferences locally for fast boot
  static const _keyMode = 'pref_mode'; // light/dark
  static const _keyGoal = 'pref_goal'; 

  AuthRepository(this._storage);

  Future<void> saveSession(String token, String userId) async {
    await _storage.write(key: _keyToken, value: token);
    await _storage.write(key: _keyUserId, value: userId);
  }

  Future<String?> getToken() async => await _storage.read(key: _keyToken);
  Future<String?> getUserId() async => await _storage.read(key: _keyUserId);

  Future<void> clearSession() async {
    await _storage.delete(key: _keyToken);
    await _storage.delete(key: _keyUserId);
  }
  
  // -- Auth Actions (Need client injection or we put logic in provider) --
  // For simplicity MVP we will inject Dio or use a helper, but AuthRepository 
  // currently doesn't depend on ApiClient to avoid circular dependency.
  // We will move the actual API call logic to an AuthenticationService.
  
  // Preferences
  Future<void> saveMode(String mode) async => await _storage.write(key: _keyMode, value: mode);
  Future<String?> getMode() async => await _storage.read(key: _keyMode);
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(secureStorageProvider));
});
