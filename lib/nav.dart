import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/analytics/analytics_observer.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/home/presentation/home_page.dart';
import 'package:upflow_1/features/mind/presentation/mind_page.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_context_page.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_duration_page.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_experience_page.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_goal_page.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_plan_page.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_signup_page.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_time_page.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_welcome_page.dart';
import 'package:upflow_1/features/profile/presentation/profile_page.dart';
import 'package:upflow_1/features/programs/presentation/program_details_page.dart';
import 'package:upflow_1/features/programs/presentation/programs_page.dart';
import 'package:upflow_1/features/session/presentation/session_page.dart';
import 'package:upflow_1/features/paywall/presentation/paywall_page.dart';
import 'package:upflow_1/features/shell/presentation/app_shell_page.dart';
import 'package:upflow_1/features/sleep/presentation/sleep_page.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:upflow_1/core/auth/app_auth_cache.dart';
import 'package:upflow_1/core/auth/supabase_auth_listenable.dart';
import 'package:upflow_1/supabase/supabase_config.dart';

class AppRouter {
  static final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  static final _shellKey = GlobalKey<NavigatorState>(debugLabel: 'shell');
  static final _authListenable = SupabaseAuthListenable();
  static final Map<String, bool> _userPlanCache = {};

  /// Clear user plan cache for a specific user
  static void clearUserPlanCache(String userId) {
    _userPlanCache.remove(userId);
  }

  /// Check if user has a plan (completed onboarding)
  static Future<bool> _hasUserPlan(String userId) async {
    // Return cached result if available
    if (_userPlanCache.containsKey(userId)) {
      return _userPlanCache[userId]!;
    }

    try {
      final result = await SupabaseConfig.client
          .from('user_plans')
          .select('id')
          .eq('user_id', userId)
          .limit(1);
      final hasUserPlan = result.isNotEmpty;
      _userPlanCache[userId] = hasUserPlan;
      return hasUserPlan;
    } catch (e) {
      debugPrint('Failed to check user_plans for $userId: $e');
      return false;
    }
  }

  /// Check if user has valid subscription (only way to access app)
  /// Valid statuses are set by RevenueCat/Hotmart: 'trial' or 'premium'
  static Future<bool> _hasValidSubscription(String userId) async {
    try {
      final result = await SupabaseConfig.client
          .from('profiles')
          .select('subscription_status')
          .eq('id', userId)
          .maybeSingle();

      if (result == null) {
        debugPrint('Profile not found for user $userId');
        return false;
      }

      final subscriptionStatus = (result['subscription_status'] as String?)?.toLowerCase() ?? '';
      // Valid statuses set by RevenueCat/Hotmart: 'trial' or 'premium'
      final isValid = subscriptionStatus == 'trial' || subscriptionStatus == 'premium';
      return isValid;
    } catch (e) {
      debugPrint('Failed to check subscription for $userId: $e');
      return false;
    }
  }

  static final GoRouter router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: AppRoutePaths.onboardingWelcome,
    observers: [AnalyticsRouteObserver()],
    refreshListenable: _authListenable,
    redirect: (context, state) async {
      final session = SupabaseConfig.auth.currentSession;
      final user = session?.user;
      final loc = state.matchedLocation;

      final inOnboarding = loc.startsWith('/onboarding');
      final inPaywall = loc == AppRoutePaths.paywall;
      final inApp = !inOnboarding && !inPaywall;

      if (user == null) {
        if (inApp) return AppRoutePaths.onboardingWelcome;
        return null;
      }

      // Verifica se user já tem um plano (onboarding foi completo)
      final hasUserPlan = await _hasUserPlan(user.id);

      if (!hasUserPlan) {
        // Não completou onboarding: mantém/redireciona para onboarding
        if (!inOnboarding) return AppRoutePaths.onboardingWelcome;
        return null;
      }

      // Completou onboarding: verifica subscription
      final hasValidSubscription = await _hasValidSubscription(user.id);

      if (!hasValidSubscription) {
        // Sem subscription válida: deve estar no paywall
        if (!inPaywall) return AppRoutePaths.paywall;
        return null;
      }

      // Tem subscription válida: acessa o app
      if (inOnboarding || inPaywall) return AppRoutePaths.tabsHome;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutePaths.onboardingWelcome,
        name: AppRouteNames.onboardingWelcome,
        pageBuilder: (context, state) => const NoTransitionPage(child: OnboardingWelcomePage()),
      ),
      GoRoute(
        path: AppRoutePaths.onboardingGoal,
        name: AppRouteNames.onboardingGoal,
        pageBuilder: (context, state) => const FadeSlidePage(child: OnboardingGoalPage()),
      ),
      GoRoute(
        path: AppRoutePaths.onboardingContext,
        name: AppRouteNames.onboardingContext,
        pageBuilder: (context, state) => const FadeSlidePage(child: OnboardingContextPage()),
      ),
      GoRoute(
        path: AppRoutePaths.onboardingExperience,
        name: AppRouteNames.onboardingExperience,
        pageBuilder: (context, state) => const FadeSlidePage(child: OnboardingExperiencePage()),
      ),
      GoRoute(
        path: AppRoutePaths.onboardingTime,
        name: AppRouteNames.onboardingTime,
        pageBuilder: (context, state) => const FadeSlidePage(child: OnboardingTimePage()),
      ),
      GoRoute(
        path: AppRoutePaths.onboardingDuration,
        name: AppRouteNames.onboardingDuration,
        pageBuilder: (context, state) => const FadeSlidePage(child: OnboardingDurationPage()),
      ),
      GoRoute(
        path: AppRoutePaths.onboardingSignUp,
        name: AppRouteNames.onboardingSignUp,
        pageBuilder: (context, state) {
          final isLogin = state.extra as bool? ?? false;
          return FadeSlidePage(child: OnboardingSignUpPage(isLogin: isLogin));
        },
      ),
      GoRoute(
        path: AppRoutePaths.onboardingPlan,
        name: AppRouteNames.onboardingPlan,
        pageBuilder: (context, state) => const FadeSlidePage(child: OnboardingPlanPage()),
      ),
      ShellRoute(
        navigatorKey: _shellKey,
        builder: (context, state, child) =>
            AppShellPage(child: child, location: state.matchedLocation),
        routes: [
          GoRoute(
            path: AppRoutePaths.tabsHome,
            name: AppRouteNames.home,
            pageBuilder: (context, state) => const NoTransitionPage(child: HomePage()),
          ),
          GoRoute(
            path: AppRoutePaths.tabsSleep,
            name: AppRouteNames.sleep,
            pageBuilder: (context, state) => const NoTransitionPage(child: SleepPage()),
          ),
          GoRoute(
            path: AppRoutePaths.tabsMind,
            name: AppRouteNames.mind,
            pageBuilder: (context, state) => const NoTransitionPage(child: MindPage()),
          ),
          GoRoute(
            path: AppRoutePaths.tabsPrograms,
            name: AppRouteNames.programs,
            pageBuilder: (context, state) => const NoTransitionPage(child: ProgramsPage()),
          ),
          GoRoute(
            path: AppRoutePaths.tabsProfile,
            name: AppRouteNames.profile,
            pageBuilder: (context, state) => const NoTransitionPage(child: ProfilePage()),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: AppRoutePaths.session,
        name: AppRouteNames.session,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          final extra = state.extra;
          String? programId;
          String? source;
          if (extra is Map) {
            programId = extra['programId']?.toString();
            source = extra['source']?.toString();
          }
          return FadeSlidePage(
              child: SessionPage(sessionId: id, programId: programId, source: source));
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: AppRoutePaths.program,
        name: AppRouteNames.program,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return FadeSlidePage(child: ProgramDetailsPage(programId: id));
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: AppRoutePaths.paywall,
        name: AppRouteNames.paywall,
        pageBuilder: (context, state) => const FadeSlidePage(child: PaywallPage()),
      ),
    ],
  );
}

class FadeSlidePage<T> extends CustomTransitionPage<T> {
  const FadeSlidePage({required super.child})
      : super(
          transitionDuration: const Duration(milliseconds: 280),
          reverseTransitionDuration: const Duration(milliseconds: 220),
          transitionsBuilder: _transitionsBuilder,
        );

  static Widget _transitionsBuilder(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    final curved = CurvedAnimation(
        parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
    final slide = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(curved);
    final fade = Tween<double>(begin: 0, end: 1).animate(curved);
    return FadeTransition(opacity: fade, child: SlideTransition(position: slide, child: child));
  }
}
