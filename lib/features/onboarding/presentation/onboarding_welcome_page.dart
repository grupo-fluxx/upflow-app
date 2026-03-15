import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/l10n/l10n.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/onboarding/application/onboarding_controller.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_scaffold.dart';

class OnboardingWelcomePage extends ConsumerWidget {
  const OnboardingWelcomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    final l10n = context.l10n;

    return OnboardingScaffold(
      title: l10n.welcomeHeadline,
      subtitle: l10n.welcomeSubhead,
      body: Container(
        height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [cs.primary, cs.tertiary]),
        ),
        child: Center(
          child: Icon(Icons.self_improvement_rounded, size: 64, color: cs.onPrimary),
        ),
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: () {
                ref.read(onboardingControllerProvider.notifier).reset();
                context.go(AppRoutePaths.onboardingGoal);
              },
              icon: Icon(Icons.arrow_forward_rounded, color: cs.onPrimary),
              label: Text(l10n.getStarted, style: TextStyle(color: cs.onPrimary)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () {
                context.go(AppRoutePaths.onboardingSignUp, extra: true);
              },
              icon: Icon(Icons.login_rounded, color: cs.primary),
              label: Text(l10n.haveAccountLogin, style: TextStyle(color: cs.primary)),
            ),
          ),
        ],
      ),
    );
  }
}
