import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/onboarding/application/onboarding_controller.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_scaffold.dart';

class OnboardingExperiencePage extends ConsumerWidget {
  const OnboardingExperiencePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    void select(MeditationExperience experience) {
      ref.read(onboardingControllerProvider.notifier).setMeditationExperience(experience);
      context.go(AppRoutePaths.onboardingTime);
    }

    return OnboardingScaffold(
      title: 'Sua experiência com meditação',
      subtitle: 'Prometo: isso não é teste. É só para calibrar o começo.',
      body: Column(
        children: [
          _OptionTile(
              title: 'Nunca tentei',
              icon: Icons.looks_one_rounded,
              onTap: () => select(MeditationExperience.never)),
          const SizedBox(height: 12),
          _OptionTile(
              title: 'Tentei, mas parei',
              icon: Icons.looks_two_rounded,
              onTap: () => select(MeditationExperience.triedButStopped)),
          const SizedBox(height: 12),
          _OptionTile(
              title: 'Pratico às vezes',
              icon: Icons.looks_3_rounded,
              onTap: () => select(MeditationExperience.sometimes)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => context.go(AppRoutePaths.onboardingContext),
              icon: Icon(Icons.arrow_back_rounded, color: cs.primary),
              label: Text('Voltar', style: TextStyle(color: cs.primary)),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.title, required this.icon, required this.onTap});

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
                  color: cs.secondaryContainer, borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: cs.onSecondaryContainer),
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
