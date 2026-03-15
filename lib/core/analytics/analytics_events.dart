class AnalyticsEvents {
  static const authSignup = 'auth_signup';
  static const authLogin = 'auth_login';
  static const authGoogleStart = 'auth_google_start';

  static const onboardingPlanGenerated = 'onboarding_plan_generated';
  static const onboardingPlanGenerationFailed = 'onboarding_plan_generation_failed';

  static const sessionPlayTapped = 'session_play_tapped';
  static const sessionCompleted = 'session_completed';

  static const paywallViewed = 'paywall_viewed';
  static const paywallPurchaseSuccess = 'paywall_purchase_success';
  static const paywallPurchaseFailed = 'paywall_purchase_failed';
  static const paywallRestore = 'paywall_restore';

  static const programStartOrResume = 'program_start_or_resume';
}
