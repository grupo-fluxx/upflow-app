import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/onboarding/application/onboarding_controller.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_scaffold.dart';

class OnboardingContextPage extends ConsumerWidget {
  const OnboardingContextPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final state = ref.watch(onboardingControllerProvider);

    const options = [
      'Trabalho remoto',
      'Estudante',
      'Mãe/Pai',
      'Empreendedor',
      'Escritório',
      'Outro'
    ];

    return OnboardingScaffold(
      title: 'Seu contexto de vida',
      subtitle: 'Selecione tudo o que fizer sentido (pode ser mais de um).',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final option in options)
                FilterChip(
                  label: Text(option),
                  selected: state.lifeContexts.contains(option),
                  onSelected: (_) =>
                      ref.read(onboardingControllerProvider.notifier).toggleLifeContext(option),
                  labelStyle: TextStyle(
                      color: state.lifeContexts.contains(option)
                          ? cs.onPrimaryContainer
                          : cs.onSurface),
                  selectedColor: cs.primaryContainer,
                  checkmarkColor: cs.primary,
                  side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.25)),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.go(AppRoutePaths.onboardingGoal),
                  icon: Icon(Icons.arrow_back_rounded, color: cs.primary),
                  label: Text('Voltar', style: TextStyle(color: cs.primary)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => context.go(AppRoutePaths.onboardingExperience),
                  icon: Icon(Icons.arrow_forward_rounded, color: cs.onPrimary),
                  label: Text('Continuar', style: TextStyle(color: cs.onPrimary)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
