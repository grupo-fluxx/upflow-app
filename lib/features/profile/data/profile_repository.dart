import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

@immutable
class MyProfileRecord {
  const MyProfileRecord(
      {required this.id,
      required this.name,
      required this.email,
      required this.avatarUrl,
      required this.primaryGoal,
      required this.subscriptionStatus,
      required this.notificationEnabled,
      required this.notificationTime});

  final String id;
  final String? name;
  final String? email;
  final String? avatarUrl;
  final String? primaryGoal;
  final String? subscriptionStatus;
  final bool notificationEnabled;
  final String? notificationTime;

  static MyProfileRecord fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    if (id.isEmpty) throw StateError('Invalid profiles row: id is required');
    return MyProfileRecord(
      id: id,
      name: json['name'] as String?,
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      primaryGoal: json['primary_goal'] as String?,
      subscriptionStatus: json['subscription_status'] as String?,
      notificationEnabled: (json['notification_enabled'] as bool?) ?? false,
      notificationTime: json['notification_time'] as String?,
    );
  }
}

@immutable
class ProfileStats {
  const ProfileStats(
      {required this.totalCompletedSessions,
      required this.totalMinutes,
      required this.last14dSessions});

  final int totalCompletedSessions;
  final int totalMinutes;
  final int last14dSessions;
}

@immutable
class MoodPoint {
  const MoodPoint({required this.at, required this.mood});
  final DateTime at;
  final int mood;
}

@immutable
class MoodInsights {
  const MoodInsights(
      {required this.bestCategory,
      required this.bestMood,
      required this.totalSessions14d,
      required this.avgMoodAfter,
      required this.recommendationText});

  final String? bestCategory;
  final double? bestMood;
  final int totalSessions14d;
  final double? avgMoodAfter;
  final String? recommendationText;

  static MoodInsights fromJson(Map<String, dynamic> json) => MoodInsights(
        bestCategory: json['best_category']?.toString(),
        bestMood: (json['best_mood'] as num?)?.toDouble(),
        totalSessions14d: (json['total_sessions_14d'] as num?)?.toInt() ?? 0,
        avgMoodAfter: (json['avg_mood_after'] as num?)?.toDouble(),
        recommendationText: json['recommendation_text']?.toString(),
      );
}

@immutable
class AchievementRecord {
  const AchievementRecord(
      {required this.id,
      required this.key,
      required this.title,
      required this.description,
      required this.emoji,
      required this.unlockedAt});

  final String id;
  final String key;
  final String title;
  final String description;
  final String emoji;
  final DateTime? unlockedAt;

  static AchievementRecord fromJoinedRow(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    if (id.isEmpty) throw StateError('Invalid achievements row: id is required');

    DateTime? unlockedAt;
    final ua = json['user_achievements'];
    if (ua is List && ua.isNotEmpty) {
      final first = ua.first;
      if (first is Map) {
        final raw = first['unlocked_at']?.toString();
        if (raw != null && raw.isNotEmpty) unlockedAt = DateTime.tryParse(raw);
      }
    }

    return AchievementRecord(
      id: id,
      key: (json['key'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      emoji: (json['emoji'] ?? '🏅').toString(),
      unlockedAt: unlockedAt,
    );
  }

  bool get isUnlocked => unlockedAt != null;
}

class ProfileRepository {
  ProfileRepository({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;

  Future<void> updateNotificationSettings(
      {required String userId, required bool enabled, String? time}) async {
    try {
      await _client
          .from('profiles')
          .update({'notification_enabled': enabled, 'notification_time': time}).eq('id', userId);
    } catch (e) {
      debugPrint('ProfileRepository.updateNotificationSettings failed: $e');
      rethrow;
    }
  }

  Future<MyProfileRecord> fetchMyProfile(String userId) async {
    try {
      final row = await _client
          .from('profiles')
          .select(
              'id,name,email,avatar_url,primary_goal,subscription_status,notification_enabled,notification_time')
          .eq('id', userId)
          .maybeSingle();
      if (row == null) throw StateError('Profile not found for userId=$userId');
      return MyProfileRecord.fromJson((row as Map).cast<String, dynamic>());
    } catch (e) {
      debugPrint('ProfileRepository.fetchMyProfile failed: $e');
      rethrow;
    }
  }

  Future<ProfileStats> fetchStats(String userId) async {
    try {
      // Total completadas + total minutos (somatório de duration_played)
      final rows = await _client
          .from('session_logs')
          .select('duration_played,completed,completed_at')
          .eq('user_id', userId)
          .order('completed_at', ascending: false)
          .limit(2000);

      int totalCompleted = 0;
      int totalDurationSeconds = 0;

      final now = DateTime.now().toUtc();
      final since14d = now.subtract(const Duration(days: 14));
      int last14d = 0;

      for (final r in (rows as List).cast<dynamic>()) {
        if (r is! Map) continue;
        final m = r.cast<String, dynamic>();
        final completed = (m['completed'] as bool?) ?? false;
        if (completed) {
          totalCompleted += 1;
          totalDurationSeconds += (m['duration_played'] as num?)?.toInt() ?? 0;
        }

        final completedAtRaw = m['completed_at']?.toString();
        final completedAt = completedAtRaw == null ? null : DateTime.tryParse(completedAtRaw);
        if (completedAt != null && completedAt.isAfter(since14d)) last14d += 1;
      }

      return ProfileStats(
        totalCompletedSessions: totalCompleted,
        totalMinutes: (totalDurationSeconds / 60).floor(),
        last14dSessions: last14d,
      );
    } catch (e) {
      debugPrint('ProfileRepository.fetchStats failed: $e');
      rethrow;
    }
  }

  Future<List<MoodPoint>> fetchMoodSeries({required String userId, int days = 7}) async {
    try {
      final since = DateTime.now().toUtc().subtract(Duration(days: days));
      final rows = await _client
          .from('session_logs')
          .select('completed_at,mood_after')
          .eq('user_id', userId)
          .not('mood_after', 'is', null)
          .gte('completed_at', since.toIso8601String())
          .order('completed_at', ascending: true)
          .limit(200);

      final points = <MoodPoint>[];
      for (final r in (rows as List).cast<dynamic>()) {
        if (r is! Map) continue;
        final m = r.cast<String, dynamic>();
        final mood = (m['mood_after'] as num?)?.toInt();
        final raw = m['completed_at']?.toString();
        final at = raw == null ? null : DateTime.tryParse(raw);
        if (mood == null || at == null) continue;
        if (mood < 1 || mood > 5) continue;
        points.add(MoodPoint(at: at.toLocal(), mood: mood));
      }
      return points;
    } catch (e) {
      debugPrint('ProfileRepository.fetchMoodSeries failed: $e');
      rethrow;
    }
  }

  Future<MoodInsights> fetchMoodInsightsRpc() async {
    try {
      final res = await _client.rpc('get_mood_insights');
      if (res is Map) return MoodInsights.fromJson(res.cast<String, dynamic>());
      if (res is String) {
        // Algumas instalações retornam JSON como string.
        final decoded = _tryDecodeJsonMap(res);
        if (decoded != null) return MoodInsights.fromJson(decoded);
      }
      throw StateError('Unexpected get_mood_insights response: ${res.runtimeType}');
    } catch (e) {
      debugPrint('ProfileRepository.fetchMoodInsightsRpc failed: $e');
      rethrow;
    }
  }

  Map<String, dynamic>? _tryDecodeJsonMap(String raw) {
    try {
      // ignore: avoid_dynamic_calls
      final obj = jsonDecode(raw);
      if (obj is Map) return obj.cast<String, dynamic>();
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<List<AchievementRecord>> fetchAchievements(String userId) async {
    try {
      // Evita filtros em left join (podem virar inner join dependendo do PostgREST).
      final all = await _client
          .from('achievements')
          .select('id,key,title,description,emoji')
          .order('id', ascending: true);
      final unlocked = await _client
          .from('user_achievements')
          .select('achievement_id,unlocked_at')
          .eq('user_id', userId);

      final unlockedMap = <String, DateTime>{};
      for (final r in (unlocked as List).cast<dynamic>()) {
        if (r is! Map) continue;
        final m = r.cast<String, dynamic>();
        final id = (m['achievement_id'] ?? '').toString();
        final raw = m['unlocked_at']?.toString();
        final at = raw == null ? null : DateTime.tryParse(raw);
        if (id.isNotEmpty && at != null) unlockedMap[id] = at;
      }

      final items = <AchievementRecord>[];
      for (final r in (all as List).cast<dynamic>()) {
        if (r is! Map) continue;
        final m = r.cast<String, dynamic>();
        final id = (m['id'] ?? '').toString();
        if (id.isEmpty) continue;
        items.add(
          AchievementRecord(
            id: id,
            key: (m['key'] ?? '').toString(),
            title: (m['title'] ?? '').toString(),
            description: (m['description'] ?? '').toString(),
            emoji: (m['emoji'] ?? '🏅').toString(),
            unlockedAt: unlockedMap[id]?.toLocal(),
          ),
        );
      }

      return items;
    } catch (e) {
      debugPrint('ProfileRepository.fetchAchievements failed: $e');
      rethrow;
    }
  }
}
