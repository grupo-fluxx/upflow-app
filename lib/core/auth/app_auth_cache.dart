import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppAuthCache {
  static String? _userId;
  static bool? _onboardingCompleted;

  static void invalidate() {
    _userId = null;
    _onboardingCompleted = null;
  }

  static void setOnboardingCompleted({required String userId, required bool value}) {
    _userId = userId;
    _onboardingCompleted = value;
  }

  static Future<bool?> getOnboardingCompleted(SupabaseClient client, String userId) async {
    if (_userId == userId && _onboardingCompleted != null) return _onboardingCompleted;
    try {
      final row = await client
          .from('profiles')
          .select('onboarding_completed')
          .eq('id', userId)
          .maybeSingle();
      _userId = userId;
      _onboardingCompleted = (row?['onboarding_completed'] as bool?) ?? false;
      return _onboardingCompleted;
    } catch (e) {
      debugPrint('Failed to load onboarding_completed for $userId: $e');
      return null;
    }
  }
}
