import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upflow_1/features/home/data/home_repository.dart';
import 'package:upflow_1/supabase/supabase_config.dart';

final homeRepositoryProvider =
    Provider<HomeRepository>((ref) => HomeRepository(client: ref.watch(supabaseClientProvider)));

final profileSummaryProvider = FutureProvider<ProfileSummary>((ref) async {
  final user = SupabaseConfig.auth.currentUser;
  if (user == null) throw StateError('Not authenticated');
  return ref.watch(homeRepositoryProvider).fetchProfileSummary(user.id);
});

final streakSummaryProvider = FutureProvider<StreakSummary>((ref) async {
  final user = SupabaseConfig.auth.currentUser;
  if (user == null) throw StateError('Not authenticated');
  return ref.watch(homeRepositoryProvider).fetchStreakSummary(user.id);
});

final activePlanProvider = FutureProvider<UserPlanSummary?>((ref) async {
  final user = SupabaseConfig.auth.currentUser;
  if (user == null) throw StateError('Not authenticated');
  return ref.watch(homeRepositoryProvider).fetchActivePlan(user.id);
});
