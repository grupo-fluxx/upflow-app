import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/onboarding/application/onboarding_controller.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_scaffold.dart';

class OnboardingTimePage extends ConsumerWidget {
  const OnboardingTimePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    void select(PreferredTime t) {
      ref.read(onboardingControllerProvider.notifier).setPreferredTime(t);
      context.go(AppRoutePaths.onboardingDuration);
    }

    return OnboardingScaffold(
      title: 'Qual horário combina com você?',
      subtitle: 'Você pode mudar isso depois.',
      body: Column(
        children: [
          _TimeCard(
              title: 'Manhã',
              icon: Icons.wb_sunny_rounded,
              onTap: () => select(PreferredTime.morning)),
          const SizedBox(height: 12),
          _TimeCard(
              title: 'Tarde',
              icon: Icons.wb_twilight_rounded,
              onTap: () => select(PreferredTime.afternoon)),
          const SizedBox(height: 12),
          _TimeCard(
              title: 'Noite',
              icon: Icons.nightlight_round,
              onTap: () => select(PreferredTime.night)),
          const SizedBox(height: 12),
          _TimeCard(
              title: 'Antes de dormir',
              icon: Icons.bedtime_rounded,
              onTap: () => select(PreferredTime.beforeSleep)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => context.go(AppRoutePaths.onboardingExperience),
              icon: Icon(Icons.arrow_back_rounded, color: cs.primary),
              label: Text('Voltar', style: TextStyle(color: cs.primary)),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeCard extends StatelessWidget {
  const _TimeCard({required this.title, required this.icon, required this.onTap});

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
                  color: cs.tertiaryContainer, borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: cs.onTertiaryContainer),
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
