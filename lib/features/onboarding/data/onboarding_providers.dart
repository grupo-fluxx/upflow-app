import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upflow_1/features/onboarding/data/onboarding_flow_service.dart';
import 'package:upflow_1/supabase/supabase_config.dart';

final onboardingFlowServiceProvider = Provider<OnboardingFlowService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return OnboardingFlowService(client: client);
});
