import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileSummary {
  const ProfileSummary({required this.userId, required this.name, required this.primaryGoal});

  final String userId;
  final String? name;
  final String? primaryGoal;

  static ProfileSummary fromJson(Map<String, dynamic> json) {
    final userId = (json['id'] ?? '').toString();
    if (userId.isEmpty) throw StateError('Invalid profiles row: id is required.');
    return ProfileSummary(
        userId: userId,
        name: (json['name'] as String?),
        primaryGoal: (json['primary_goal'] as String?));
  }
}

class StreakSummary {
  const StreakSummary({required this.currentStreak, required this.longestStreak});

  final int currentStreak;
  final int longestStreak;

  static StreakSummary fromJson(Map<String, dynamic> json) => StreakSummary(
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longest_streak'] as num?)?.toInt() ?? 0);
}

class UserPlanDay {
  const UserPlanDay({required this.day, required this.sessionId});

  final int day;
  final String sessionId;

  static UserPlanDay fromJson(Map<String, dynamic> json) {
    final day = (json['day'] as num?)?.toInt() ?? 0;
    final sessionId = (json['session_id'] ?? '').toString();
    if (day <= 0 || sessionId.isEmpty) throw StateError('Invalid user_plans.sessions_order entry.');
    return UserPlanDay(day: day, sessionId: sessionId);
  }
}

class UserPlanSummary {
  const UserPlanSummary(
      {required this.id,
      required this.currentDay,
      required this.status,
      required this.sessionsOrder});

  final String id;
  final int currentDay;
  final String status;
  final List<UserPlanDay> sessionsOrder;

  static UserPlanSummary fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    if (id.isEmpty) throw StateError('Invalid user_plans row: id is required.');

    final sessionsOrderRaw = (json['sessions_order'] as List?)?.cast<dynamic>() ?? const [];
    final order = <UserPlanDay>[];
    for (final e in sessionsOrderRaw) {
      if (e is Map) {
        try {
          order.add(UserPlanDay.fromJson(e.cast<String, dynamic>()));
        } catch (err) {
          debugPrint('Skipping invalid sessions_order entry: $err');
        }
      }
    }

    return UserPlanSummary(
      id: id,
      currentDay: (json['current_day'] as num?)?.toInt() ?? 1,
      status: (json['status'] ?? 'active').toString(),
      sessionsOrder: order,
    );
  }

  String? sessionIdForDay(int day) {
    for (final entry in sessionsOrder) {
      if (entry.day == day) return entry.sessionId;
    }
    return null;
  }
}

class HomeRepository {
  HomeRepository({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;

  Future<ProfileSummary> fetchProfileSummary(String userId) async {
    try {
      final row = await _client
          .from('profiles')
          .select('id,name,primary_goal')
          .eq('id', userId)
          .maybeSingle();
      if (row == null) throw StateError('Profile not found for userId=$userId');
      return ProfileSummary.fromJson((row as Map).cast<String, dynamic>());
    } catch (e) {
      debugPrint('HomeRepository.fetchProfileSummary failed: $e');
      rethrow;
    }
  }

  Future<StreakSummary> fetchStreakSummary(String userId) async {
    try {
      final row = await _client
          .from('streaks')
          .select('current_streak,longest_streak')
          .eq('user_id', userId)
          .maybeSingle();
      if (row == null) return const StreakSummary(currentStreak: 0, longestStreak: 0);
      return StreakSummary.fromJson((row as Map).cast<String, dynamic>());
    } catch (e) {
      debugPrint('HomeRepository.fetchStreakSummary failed: $e');
      rethrow;
    }
  }

  Future<UserPlanSummary?> fetchActivePlan(String userId) async {
    try {
      final row = await _client
          .from('user_plans')
          .select('id,current_day,status,sessions_order')
          .eq('user_id', userId)
          .order('started_at', ascending: false)
          .limit(1)
          .maybeSingle();
      if (row == null) return null;
      final plan = UserPlanSummary.fromJson((row as Map).cast<String, dynamic>());
      return plan.status == 'active' ? plan : plan;
    } catch (e) {
      debugPrint('HomeRepository.fetchActivePlan failed: $e');
      rethrow;
    }
  }
}
