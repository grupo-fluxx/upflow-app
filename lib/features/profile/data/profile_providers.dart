import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upflow_1/core/notifications/notifications_providers.dart';
import 'package:upflow_1/features/profile/data/profile_repository.dart';
import 'package:upflow_1/supabase/supabase_config.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
    (ref) => ProfileRepository(client: ref.watch(supabaseClientProvider)));

final myProfileProvider = FutureProvider<MyProfileRecord>((ref) async {
  final user = SupabaseConfig.auth.currentUser;
  if (user == null) throw StateError('Not authenticated');
  return ref.watch(profileRepositoryProvider).fetchMyProfile(user.id);
});

final profileStatsProvider = FutureProvider<ProfileStats>((ref) async {
  final user = SupabaseConfig.auth.currentUser;
  if (user == null) throw StateError('Not authenticated');
  return ref.watch(profileRepositoryProvider).fetchStats(user.id);
});

final moodSeriesProvider = FutureProvider<List<MoodPoint>>((ref) async {
  final user = SupabaseConfig.auth.currentUser;
  if (user == null) throw StateError('Not authenticated');
  return ref.watch(profileRepositoryProvider).fetchMoodSeries(userId: user.id, days: 7);
});

final moodInsightsProvider = FutureProvider<MoodInsights>(
    (ref) async => ref.watch(profileRepositoryProvider).fetchMoodInsightsRpc());

final achievementsProvider = FutureProvider<List<AchievementRecord>>((ref) async {
  final user = SupabaseConfig.auth.currentUser;
  if (user == null) throw StateError('Not authenticated');
  return ref.watch(profileRepositoryProvider).fetchAchievements(user.id);
});

final updateNotificationsProvider =
    Provider<Future<void> Function({required bool enabled, String? time})>((ref) {
  return ({required bool enabled, String? time}) async {
    final user = SupabaseConfig.auth.currentUser;
    if (user == null) throw StateError('Not authenticated');

    await ref
        .read(profileRepositoryProvider)
        .updateNotificationSettings(userId: user.id, enabled: enabled, time: time);

    // Mantém o OneSignal em sincronia com a preferência do usuário.
    final oneSignal = ref.read(oneSignalServiceProvider);
    await oneSignal.setPushEnabled(enabled);
    await oneSignal.setNotificationTimeTag(time);

    ref.invalidate(myProfileProvider);
  };
});
