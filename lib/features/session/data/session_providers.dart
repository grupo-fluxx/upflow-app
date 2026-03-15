import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upflow_1/features/session/data/session_repository.dart';
import 'package:upflow_1/supabase/supabase_config.dart';

final sessionRepositoryProvider = Provider<SessionRepository>(
    (ref) => SessionRepository(client: ref.watch(supabaseClientProvider)));

final sessionByIdProvider = FutureProvider.family<SessionRecord, String>((ref, id) async {
  final repo = ref.watch(sessionRepositoryProvider);
  return repo.fetchById(id);
});
