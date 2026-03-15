import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/onboarding/application/onboarding_controller.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_scaffold.dart';

class OnboardingGoalPage extends ConsumerWidget {
  const OnboardingGoalPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    void select(PrimaryGoal goal) {
      ref.read(onboardingControllerProvider.notifier).setPrimaryGoal(goal);
      context.go(AppRoutePaths.onboardingContext);
    }

    return OnboardingScaffold(
      title: 'Qual é o seu objetivo principal?',
      subtitle: 'Isso ajuda a montar seu plano inicial de 21 dias.',
      body: Column(
        children: [
          _GoalCard(
              title: 'Dormir melhor',
              icon: Icons.nights_stay_rounded,
              onTap: () => select(PrimaryGoal.sleepBetter)),
          const SizedBox(height: 12),
          _GoalCard(
              title: 'Reduzir ansiedade',
              icon: Icons.favorite_rounded,
              onTap: () => select(PrimaryGoal.reduceAnxiety)),
          const SizedBox(height: 12),
          _GoalCard(
              title: 'Focar mais',
              icon: Icons.center_focus_strong_rounded,
              onTap: () => select(PrimaryGoal.focusMore)),
          const SizedBox(height: 12),
          _GoalCard(
              title: 'Melhorar humor',
              icon: Icons.wb_sunny_rounded,
              onTap: () => select(PrimaryGoal.improveMood)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => context.go(AppRoutePaths.onboardingWelcome),
              icon: Icon(Icons.arrow_back_rounded, color: cs.primary),
              label: Text('Voltar', style: TextStyle(color: cs.primary)),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.title, required this.icon, required this.onTap});

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                  color: cs.primaryContainer, borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: cs.primary),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(title, style: text.titleSmall?.copyWith(color: cs.onSurface))),
            Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
