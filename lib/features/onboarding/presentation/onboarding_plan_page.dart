import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/analytics/analytics_events.dart';
import 'package:upflow_1/core/analytics/analytics_providers.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/onboarding/application/onboarding_controller.dart';
import 'package:upflow_1/features/onboarding/data/onboarding_providers.dart';
import 'package:upflow_1/features/onboarding/presentation/onboarding_scaffold.dart';
import 'package:upflow_1/supabase/supabase_config.dart';

class OnboardingPlanPage extends ConsumerStatefulWidget {
  const OnboardingPlanPage({super.key});

  @override
  ConsumerState<OnboardingPlanPage> createState() => _OnboardingPlanPageState();
}

class _OnboardingPlanPageState extends ConsumerState<OnboardingPlanPage> {
  int _step = 0;
  Timer? _timer;
  bool _isDone = false;
  String? _error;
  List<Map<String, dynamic>> _preview = const [];

  static const _lines = [
    'Analisando seu objetivo…',
    'Selecionando sessões ideais…',
    'Intercalando micro-práticas…',
    'Montando seus 21 dias…',
    'Pronto.',
  ];

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(milliseconds: 600), (t) {
      if (!mounted) return;
      setState(() => _step = (_step + 1).clamp(0, _lines.length));
      if (_step >= _lines.length) t.cancel();
    });

    unawaited(_runGeneration());
  }

  Future<void> _runGeneration() async {
    final started = DateTime.now();
    try {
      final user = SupabaseConfig.auth.currentUser;
      if (user == null) throw StateError('No authenticated user.');

      final onboarding = ref.read(onboardingControllerProvider);
      final flow = ref.read(onboardingFlowServiceProvider);

      final result = await flow.generateAndPersistPlan(user: user, onboarding: onboarding);

      final elapsed = DateTime.now().difference(started);
      await ref.read(analyticsServiceProvider).capture(
        AnalyticsEvents.onboardingPlanGenerated,
        properties: {
          'elapsed_ms': elapsed.inMilliseconds,
          'primary_goal': onboarding.primaryGoal?.name,
          'preferred_time': onboarding.preferredTime?.name,
          'duration_min': onboarding.sessionDurationMinutes,
          'experience': onboarding.meditationExperience?.name,
        },
      );
      final remaining = const Duration(seconds: 3) - elapsed;
      if (remaining > Duration.zero) await Future<void>.delayed(remaining);

      if (!mounted) return;
      setState(() {
        _preview = result.preview;
        _isDone = true;
        _step = _lines.length;
      });
    } catch (e) {
      debugPrint('Plan generation failed: $e');
      await ref.read(analyticsServiceProvider).capture(
        AnalyticsEvents.onboardingPlanGenerationFailed,
        properties: {'error': e.toString()},
      );
      if (!mounted) return;
      setState(() {
        _error =
            'Não conseguimos gerar seu plano. Verifique se o seed do catálogo está ok e tente novamente.';
        _isDone = false;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final visible = _lines.take(_step.clamp(0, _lines.length)).toList(growable: false);

    return OnboardingScaffold(
      title: 'Gerando seu plano',
      subtitle: 'Ajustado ao seu momento — e ao tempo que você tem.',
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
                Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: _isDone
                          ? Icon(Icons.check_circle_rounded, color: cs.primary, size: 18)
                          : CircularProgressIndicator(strokeWidth: 2.5, color: cs.primary),
                    ),
                    const SizedBox(width: 10),
                    Text(_isDone ? 'Plano pronto' : 'Construindo…',
                        style: text.titleSmall?.copyWith(color: cs.onSurface)),
                  ],
                ),
                const SizedBox(height: 14),
                if (_error != null)
                  Text(_error!, style: text.bodyMedium?.copyWith(color: cs.error, height: 1.4))
                else
                  for (final l in visible)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(l,
                          style:
                              text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4)),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 250),
            opacity: _isDone ? 1 : 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Preview do plano', style: text.titleMedium?.copyWith(color: cs.onSurface)),
                const SizedBox(height: 10),
                for (final item in _preview) ...[
                  _PlanPreviewItem(
                    day: (item['day'] as int?) ?? 1,
                    title: (item['title'] as String?) ?? 'Sessão',
                    minutes: (((item['duration_seconds'] as num?) ?? 60) / 60).round().clamp(1, 90),
                    icon: ((item['type'] as String?) == 'micro')
                        ? Icons.bolt_rounded
                        : Icons.spa_rounded,
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _isDone ? () => context.pushReplacement(AppRoutePaths.tabsHome) : null,
                    icon: Icon(Icons.play_arrow_rounded, color: cs.onPrimary),
                    label: Text('Começar meu plano', style: TextStyle(color: cs.onPrimary)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottom: SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton.icon(
          onPressed: _isDone ? null : () => context.go(AppRoutePaths.onboardingSignUp),
          icon: Icon(Icons.arrow_back_rounded, color: cs.primary),
          label: Text('Voltar', style: TextStyle(color: cs.primary)),
        ),
      ),
    );
  }
}

class _PlanPreviewItem extends StatelessWidget {
  const _PlanPreviewItem(
      {required this.day, required this.title, required this.minutes, required this.icon});

  final int day;
  final String title;
  final int minutes;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration:
                BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: cs.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dia $day', style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text(title, style: text.titleSmall?.copyWith(color: cs.onSurface)),
              ],
            ),
          ),
          Text('${minutes}m', style: text.labelLarge?.copyWith(color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}
