import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:upflow_1/features/player/data/models/mood_value.dart';

/// Repository for session log creation and updates.
///
/// Handles insertion of session completion records with mood validation.
class SessionLogRepository {
  SessionLogRepository({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;

  /// Records a completed session with optional mood rating.
  ///
  /// Throws [StateError] if mood_after is invalid (not 1-5).
  /// Throws if Supabase insert fails.
  Future<void> logSessionCompletion({
    required String userId,
    required String sessionId,
    required int durationSeconds,
    int? moodAfter,
    String? source, // 'plan' | 'catalog' | 'quick' | 'program' | 'micro'
    bool completed = true,
  }) async {
    try {
      // Validate mood if provided
      MoodValue? validatedMood;
      if (moodAfter != null) {
        validatedMood = MoodValue(moodAfter);
      }

      await _client.from('session_logs').insert({
        'user_id': userId,
        'session_id': sessionId,
        'duration_played': durationSeconds,
        'mood_after': validatedMood?.value,
        'completed': completed,
        'source': source,
        'completed_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('SessionLogRepository.logSessionCompletion failed: $e');
      rethrow;
    }
  }

  /// Updates mood rating for an existing session log.
  ///
  /// Throws [StateError] if mood_after is invalid.
  Future<void> updateSessionMood({
    required String sessionLogId,
    required int moodAfter,
  }) async {
    try {
      // Validate mood
      final validatedMood = MoodValue(moodAfter);

      await _client
          .from('session_logs')
          .update({'mood_after': validatedMood.value}).eq('id', sessionLogId);
    } catch (e) {
      debugPrint('SessionLogRepository.updateSessionMood failed: $e');
      rethrow;
    }
  }

  /// Updates progress for an active session (not yet completed).
  ///
  /// Used for tracking listen progress during playback.
  Future<void> updateSessionProgress({
    required String sessionLogId,
    required int progressSeconds,
    required int durationPlayedSeconds,
  }) async {
    try {
      await _client.from('session_logs').update({
        'progress_seconds': progressSeconds,
        'duration_played': durationPlayedSeconds,
      }).eq('id', sessionLogId);
    } catch (e) {
      debugPrint('SessionLogRepository.updateSessionProgress failed: $e');
      rethrow;
    }
  }

  /// Soft-delete a session log (sets deleted_at).
  Future<void> deleteSessionLog(String sessionLogId) async {
    try {
      await _client
          .from('session_logs')
          .update({'deleted_at': DateTime.now().toIso8601String()})
          .eq('id', sessionLogId);
    } catch (e) {
      debugPrint('SessionLogRepository.deleteSessionLog failed: $e');
      rethrow;
    }
  }
}
