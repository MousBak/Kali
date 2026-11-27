import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kali_app/core/providers/core_providers.dart';
import 'package:kali_app/features/profile/models/user_profile.dart';
import 'package:kali_app/core/theme/kali_theme.dart';
import 'package:kali_app/features/auth/services/auth_service.dart'; // For authRepositoryProvider

// Add Auth State here
final userProvider = FutureProvider<String?>((ref) async => ref.watch(authRepositoryProvider).getUserId());

final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final userId = await ref.watch(userProvider.future);
  if (userId == null || userId == 'temp_id') return null;
  
  final client = ref.watch(apiClientProvider);
  try {
    final res = await client.get('/user/profile');
    final data = res.data is Map ? Map<String, dynamic>.from(res.data as Map) : <String, dynamic>{};
    return UserProfile.fromJson(data);
  } catch (e) {
    // If 401 (not authenticated), return null gracefully
    // This prevents render crashes from unhandled exceptions in the draw frame
    if (e.toString().contains('401') || e.toString().contains('Not authenticated')) {
      return null;
    }
    rethrow;
  }
});

class ProfileNotifier extends StateNotifier<AsyncValue<UserProfile?>> {
  final Ref ref;
  ProfileNotifier(this.ref) : super(const AsyncValue.loading());

  Future<void> updateGoal(String goal) async {
    try {
      final client = ref.read(apiClientProvider);
      final newMode = goal == 'perte_poids' ? 'light' : 'dark';
      
      await client.put('/user/profile', data: {
        'goal': goal,
        'mode': newMode
      });
      
      // Update local state optimistic or refresh
      ref.invalidate(userProfileProvider);
      
      // Sync global theme/mode
      ref.read(dualModeProvider.notifier).state = 
          newMode == 'light' ? DualMode.light : DualMode.dark;
          
    } catch (e) {
      // Handle error
      print(e);
    }
  }
}
