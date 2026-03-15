import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upflow_1/features/programs/data/program_repository.dart';
import 'package:upflow_1/supabase/supabase_config.dart';

final programRepositoryProvider =
    Provider<ProgramRepository>((ref) => ProgramRepository(client: SupabaseConfig.client));

final featuredProgramsProvider = FutureProvider<List<ProgramRecord>>((ref) async {
  final repo = ref.watch(programRepositoryProvider);
  return repo.fetchFeatured(limit: 10);
});

final programByIdProvider = FutureProvider.family<ProgramRecord, String>((ref, id) async {
  final repo = ref.watch(programRepositoryProvider);
  return repo.fetchById(id);
});

final programScheduleProvider =
    FutureProvider.family<List<ProgramScheduleEntry>, String>((ref, programId) async {
  final repo = ref.watch(programRepositoryProvider);
  return repo.fetchSchedule(programId);
});

final userProgramStatusProvider =
    FutureProvider.family<UserProgramStatus?, String>((ref, programId) async {
  final userId = SupabaseConfig.auth.currentSession?.user.id;
  if (userId == null) return null;
  final repo = ref.watch(programRepositoryProvider);
  return repo.fetchUserProgramStatus(userId: userId, programId: programId);
});
