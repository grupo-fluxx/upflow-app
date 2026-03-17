import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:upflow_1/core/auth/app_auth_cache.dart';
import 'package:upflow_1/features/onboarding/application/onboarding_controller.dart';
import 'package:upflow_1/nav.dart';

class OnboardingFlowService {
  OnboardingFlowService({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;

  Future<void> upsertProfileAfterSignUp(
      {required User user, required String email, required OnboardingState onboarding}) async {
    try {
      final patch = onboarding.toProfilePatch(userId: user.id, email: email);
      await _client.from('profiles').upsert(patch);
      AppAuthCache.setOnboardingCompleted(userId: user.id, value: false);
    } on PostgrestException catch (e) {
      // If RLS is not configured yet to allow the user to insert/update their own profile,
      // Supabase returns 42501. We don't want to block onboarding/signup UX because of this.
      if (e.code == '42501') {
        debugPrint('profiles upsert blocked by RLS (42501) during signup; skipping profile write.');
        return;
      }
      debugPrint(
          'upsertProfileAfterSignUp failed PostgrestException: ${e.message} (code=${e.code})');
      rethrow;
    } catch (e) {
      debugPrint('upsertProfileAfterSignUp failed: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> _fetchCandidateSessions(
      {required int maxDurationSeconds, required bool preferSleep, required bool isMicro}) async {
    var query = _client.from('sessions').select('id,title,duration_seconds,type,category');

    if (isMicro) {
      query = query.eq('type', 'micro').lte('duration_seconds', 90);
    } else if (preferSleep) {
      query = query.eq('type', 'sleep').lte('duration_seconds', maxDurationSeconds);
    } else {
      // Meditação / foco / humor entram como meditation por enquanto.
      query = query.eq('type', 'meditation').lte('duration_seconds', maxDurationSeconds);
    }

    // Não assumimos sort específico no seed; randomizamos no client.
    final rows = await query.limit(200);
    return (rows as List).cast<Map<String, dynamic>>();
  }

  Future<({List<Map<String, dynamic>> order, List<Map<String, dynamic>> preview})>
      generateAndPersistPlan({required User user, required OnboardingState onboarding}) async {
    try {
      final maxDurationSeconds = (onboarding.sessionDurationMinutes * 60 * 1.3).round();
      final preferSleep = onboarding.primaryGoal == PrimaryGoal.sleepBetter;

      final candidates = await _fetchCandidateSessions(
          maxDurationSeconds: maxDurationSeconds, preferSleep: preferSleep, isMicro: false);
      final microCandidates = await _fetchCandidateSessions(
          maxDurationSeconds: maxDurationSeconds, preferSleep: preferSleep, isMicro: true);

      if (candidates.isEmpty) {
        throw StateError(
            'No sessions candidates found for plan generation (check seed data in sessions table).');
      }

      final rng = Random();
      final shuffled = [...candidates]..shuffle(rng);
      final shuffledMicro =
          microCandidates.isEmpty ? <Map<String, dynamic>>[] : ([...microCandidates]..shuffle(rng));

      final microDays = <int>{3, 6, 9, 12, 15, 18, 21};
      int cursor = 0;
      int microCursor = 0;

      final sessionsOrder = <Map<String, dynamic>>[];
      final previewItems = <Map<String, dynamic>>[];

      for (var day = 1; day <= 21; day++) {
        final isMicroDay = microDays.contains(day);
        Map<String, dynamic> chosen;

        if (isMicroDay && shuffledMicro.isNotEmpty) {
          chosen = shuffledMicro[microCursor % shuffledMicro.length];
          microCursor++;
        } else {
          chosen = shuffled[cursor % shuffled.length];
          cursor++;
        }

        sessionsOrder.add({'day': day, 'session_id': chosen['id']});
        if (previewItems.length < 3) {
          previewItems.add({
            'day': day,
            'session_id': chosen['id'],
            'title': chosen['title'],
            'duration_seconds': chosen['duration_seconds'],
            'type': chosen['type'],
          });
        }
      }

      final nowIso = DateTime.now().toUtc().toIso8601String();
      final inserted = await _client.from('user_plans').insert({
        'user_id': user.id,
        'plan_type': '21-day',
        'sessions_order': sessionsOrder,
        'current_day': 1,
        'started_at': nowIso,
        'status': 'active',
      }).select('id');

      debugPrint('user_plans inserted: $inserted');

      // Invalidate user plan cache so GoRouter redirect picks up the new plan
      AppRouter.clearUserPlanCache(user.id);

      try {
        await _client
            .from('profiles')
            .update({'onboarding_completed': true, 'updated_at': nowIso}).eq('id', user.id);
        AppAuthCache.setOnboardingCompleted(userId: user.id, value: true);
      } on PostgrestException catch (e) {
        if (e.code == '42501') {
          debugPrint(
              'profiles update blocked by RLS (42501) when marking onboarding_completed; skipping.');
        } else {
          rethrow;
        }
      }

      return (order: sessionsOrder, preview: previewItems);
    } catch (e) {
      debugPrint('generateAndPersistPlan failed: $e');
      rethrow;
    }
  }
}
