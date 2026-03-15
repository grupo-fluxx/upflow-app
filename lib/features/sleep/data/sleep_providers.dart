import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upflow_1/features/sleep/data/sleep_repository.dart';
import 'package:upflow_1/supabase/supabase_config.dart';

final sleepRepositoryProvider =
    Provider<SleepRepository>((ref) => SleepRepository(client: ref.watch(supabaseClientProvider)));

final recentSleepLogsProvider = FutureProvider<List<SleepLogRecord>>((ref) async {
  final userId = SupabaseConfig.auth.currentSession?.user.id;
  if (userId == null) return const [];
  return ref.watch(sleepRepositoryProvider).fetchRecentLogs(userId: userId, limit: 14);
});
