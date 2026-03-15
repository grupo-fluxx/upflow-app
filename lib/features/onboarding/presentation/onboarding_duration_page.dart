import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/onboarding/application/onboarding_controller.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_scaffold.dart';

class OnboardingDurationPage extends ConsumerStatefulWidget {
  const OnboardingDurationPage({super.key});

  @override
  ConsumerState<OnboardingDurationPage> createState() => _OnboardingDurationPageState();
}

class _OnboardingDurationPageState extends ConsumerState<OnboardingDurationPage> {
  static const _stops = <double>[3, 5, 10, 15];

  late double _value;

  @override
  void initState() {
    super.initState();
    _value = ref.read(onboardingControllerProvider).sessionDurationMinutes.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return OnboardingScaffold(
      title: 'Quanto tempo por sessão?',
      subtitle: 'Escolha um ritmo realista. Consistência > intensidade.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_value.toInt()} min',
                    style: text.headlineSmall?.copyWith(color: cs.onSurface)),
                const SizedBox(height: 10),
                Slider(
                  value: _value,
                  min: _stops.first,
                  max: _stops.last,
                  divisions: _stops.length - 1,
                  onChanged: (v) {
                    setState(() => _value = v);
                    ref
                        .read(onboardingControllerProvider.notifier)
                        .setSessionDurationMinutes(v.toInt());
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _stops
                      .map((s) => Text('${s.toInt()}',
                          style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant)))
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.go(AppRoutePaths.onboardingTime),
                  icon: Icon(Icons.arrow_back_rounded, color: cs.primary),
                  label: Text('Voltar', style: TextStyle(color: cs.primary)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => context.go(AppRoutePaths.onboardingSignUp),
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
