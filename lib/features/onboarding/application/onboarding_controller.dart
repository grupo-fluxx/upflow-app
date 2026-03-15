import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PrimaryGoal { sleepBetter, reduceAnxiety, focusMore, improveMood }

enum MeditationExperience { never, triedButStopped, sometimes }

enum PreferredTime { morning, afternoon, night, beforeSleep }

@immutable
class OnboardingState {
  const OnboardingState({
    this.primaryGoal,
    this.lifeContexts = const <String>[],
    this.meditationExperience,
    this.preferredTime,
    this.sessionDurationMinutes = 5,
    this.hasAcceptedTerms = false,
  });

  final PrimaryGoal? primaryGoal;
  final List<String> lifeContexts;
  final MeditationExperience? meditationExperience;
  final PreferredTime? preferredTime;
  final int sessionDurationMinutes;
  final bool hasAcceptedTerms;

  OnboardingState copyWith({
    PrimaryGoal? primaryGoal,
    List<String>? lifeContexts,
    MeditationExperience? meditationExperience,
    PreferredTime? preferredTime,
    int? sessionDurationMinutes,
    bool? hasAcceptedTerms,
  }) {
    return OnboardingState(
      primaryGoal: primaryGoal ?? this.primaryGoal,
      lifeContexts: lifeContexts ?? this.lifeContexts,
      meditationExperience: meditationExperience ?? this.meditationExperience,
      preferredTime: preferredTime ?? this.preferredTime,
      sessionDurationMinutes: sessionDurationMinutes ?? this.sessionDurationMinutes,
      hasAcceptedTerms: hasAcceptedTerms ?? this.hasAcceptedTerms,
    );
  }

  Map<String, dynamic> toProfilePatch({required String userId, required String email}) {
    return {
      'id': userId,
      'email': email,
      'primary_goal': primaryGoal?.name,
      'life_context': lifeContexts,
      'meditation_experience': meditationExperience?.name,
      'preferred_time': preferredTime?.name,
      'session_duration': sessionDurationMinutes,
      'notification_enabled': false,
      'subscription_status': 'trial',
      'onboarding_completed': false,
      'consent_accepted_at': DateTime.now().toUtc().toIso8601String(),
      'terms_version': 'v1',
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }
}

class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void setPrimaryGoal(PrimaryGoal goal) => state = state.copyWith(primaryGoal: goal);

  void toggleLifeContext(String option) {
    final next = {...state.lifeContexts};
    if (next.contains(option)) {
      next.remove(option);
    } else {
      next.add(option);
    }
    state = state.copyWith(lifeContexts: next.toList(growable: false));
  }

  void setMeditationExperience(MeditationExperience experience) =>
      state = state.copyWith(meditationExperience: experience);

  void setPreferredTime(PreferredTime time) => state = state.copyWith(preferredTime: time);

  void setSessionDurationMinutes(int minutes) =>
      state = state.copyWith(sessionDurationMinutes: minutes);

  void setHasAcceptedTerms(bool accepted) => state = state.copyWith(hasAcceptedTerms: accepted);

  void reset() => state = const OnboardingState();
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(OnboardingController.new);
