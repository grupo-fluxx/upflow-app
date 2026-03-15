import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/home/data/home_providers.dart';
import 'package:upflow_1/core/notifications/notifications_providers.dart';
import 'package:upflow_1/features/profile/data/profile_providers.dart';
import 'package:upflow_1/features/profile/data/profile_repository.dart';
import 'package:upflow_1/features/profile/presentation/widgets/achievement_grid.dart';
import 'package:upflow_1/features/profile/presentation/widgets/mood_sparkline.dart';
import 'package:upflow_1/features/profile/presentation/widgets/profile_stat_card.dart';
import 'package:upflow_1/supabase/supabase_config.dart';
import 'package:upflow_1/theme.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: DefaultTabController(
        length: 2,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Perfil', style: text.titleLarge?.copyWith(color: cs.onSurface)),
              const SizedBox(height: 10),
              TabBar(
                dividerColor: Colors.transparent,
                labelColor: cs.onSurface,
                unselectedLabelColor: cs.onSurfaceVariant,
                indicatorColor: cs.primary,
                indicatorSize: TabBarIndicatorSize.tab,
                tabs: const [
                  Tab(text: 'Progresso'),
                  Tab(text: 'Conta'),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TabBarView(
                  children: [
                    _ProgressTab(),
                    _AccountTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final profileAsync = ref.watch(myProfileProvider);
    final streakAsync = ref.watch(streakSummaryProvider);
    final statsAsync = ref.watch(profileStatsProvider);
    final moodSeriesAsync = ref.watch(moodSeriesProvider);
    final insightsAsync = ref.watch(moodInsightsProvider);
    final achievementsAsync = ref.watch(achievementsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(myProfileProvider);
        ref.invalidate(streakSummaryProvider);
        ref.invalidate(profileStatsProvider);
        ref.invalidate(moodSeriesProvider);
        ref.invalidate(moodInsightsProvider);
        ref.invalidate(achievementsProvider);
      },
      color: cs.primary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          profileAsync.when(
            data: (p) => _ProfileHero(name: p.name ?? 'Sua jornada', primaryGoal: p.primaryGoal),
            loading: () => _SkeletonHero(),
            error: (e, _) =>
                _ErrorCard(message: 'Não foi possível carregar seu perfil.', details: e.toString()),
          ),
          const SizedBox(height: 14),
          Text('Seu ritmo', style: text.titleMedium?.copyWith(color: cs.onSurface)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: streakAsync.when(
                  data: (s) => ProfileStatCard(
                      icon: Icons.local_fire_department_rounded,
                      label: 'Streak atual',
                      value: '${s.currentStreak} dias'),
                  loading: () => const _LoadingStatCard(),
                  error: (e, _) => ProfileStatCard(
                      icon: Icons.local_fire_department_rounded, label: 'Streak atual', value: '—'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: streakAsync.when(
                  data: (s) => ProfileStatCard(
                      icon: Icons.emoji_events_rounded,
                      label: 'Maior streak',
                      value: '${s.longestStreak} dias'),
                  loading: () => const _LoadingStatCard(),
                  error: (e, _) => ProfileStatCard(
                      icon: Icons.emoji_events_rounded, label: 'Maior streak', value: '—'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          statsAsync.when(
            data: (s) => Row(
              children: [
                Expanded(
                    child: ProfileStatCard(
                        icon: Icons.play_circle_fill_rounded,
                        label: 'Sessões concluídas',
                        value: '${s.totalCompletedSessions}')),
                const SizedBox(width: 12),
                Expanded(
                    child: ProfileStatCard(
                        icon: Icons.schedule_rounded,
                        label: 'Tempo praticado',
                        value: '${s.totalMinutes} min')),
              ],
            ),
            loading: () => const Row(children: [
              Expanded(child: _LoadingStatCard()),
              SizedBox(width: 12),
              Expanded(child: _LoadingStatCard())
            ]),
            error: (e, _) =>
                _ErrorCard(message: 'Não foi possível carregar seus stats.', details: e.toString()),
          ),
          const SizedBox(height: 18),
          Text('Humor (últimos 7 dias)', style: text.titleMedium?.copyWith(color: cs.onSurface)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9)),
            ),
            child: moodSeriesAsync.when(
              data: (points) {
                if (points.isEmpty) {
                  return Text(
                      'Faça o check-in de humor ao concluir uma sessão para ver o gráfico aqui.',
                      style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant));
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MoodSparkline(points: points),
                    const SizedBox(height: 8),
                    Text('Escala de 1 (baixo) a 5 (alto).',
                        style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                  ],
                );
              },
              loading: () => const _LoadingBox(height: 110),
              error: (e, _) => _ErrorInline(
                  message: 'Não foi possível carregar o gráfico.', details: e.toString()),
            ),
          ),
          const SizedBox(height: 14),
          insightsAsync.when(
            data: (insights) => _InsightCard(insights: insights),
            loading: () => const _LoadingBox(height: 106),
            error: (e, _) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                  child:
                      Text('Conquistas', style: text.titleMedium?.copyWith(color: cs.onSurface))),
              achievementsAsync.when(
                data: (items) {
                  final unlocked = items.where((e) => e.isUnlocked).length;
                  return Text('$unlocked/${items.length}',
                      style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant));
                },
                loading: () => const SizedBox.shrink(),
                error: (e, _) => const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          achievementsAsync.when(
            data: (items) {
              if (items.isEmpty)
                return Text('Sem conquistas configuradas ainda.',
                    style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant));
              return AchievementGrid(items: items);
            },
            loading: () => const _LoadingBox(height: 220),
            error: (e, _) => _ErrorInline(
                message: 'Não foi possível carregar as conquistas.', details: e.toString()),
          ),
        ],
      ),
    );
  }
}

class _AccountTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final user = SupabaseConfig.auth.currentUser;
    if (user == null) {
      return Center(
        child: Text('Faça login para ver sua conta.',
            style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
      );
    }

    final profileAsync = ref.watch(myProfileProvider);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        profileAsync.when(
          data: (p) {
            final updateNotifications = ref.read(updateNotificationsProvider);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9)),
                  ),
                  child: Column(
                    children: [
                      _AccountRow(label: 'Email', value: p.email ?? user.email ?? '—'),
                      const SizedBox(height: 10),
                      _AccountRow(label: 'Status', value: _formatSubStatus(p.subscriptionStatus)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Notificações',
                                    style: text.titleSmall?.copyWith(color: cs.onSurface)),
                                const SizedBox(height: 2),
                                Text(
                                  p.notificationEnabled
                                      ? (p.notificationTime == null
                                          ? 'Defina um horário para receber lembretes diários.'
                                          : 'Horário: ${p.notificationTime}')
                                      : 'Ative para receber lembretes diários.',
                                  style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: p.notificationEnabled,
                            activeColor: cs.primary,
                            onChanged: (v) async {
                              try {
                                if (v) {
                                  final oneSignal = ref.read(oneSignalServiceProvider);
                                  await oneSignal.requestPermission();
                                }
                                await updateNotifications(enabled: v, time: p.notificationTime);
                              } catch (e) {
                                debugPrint('Failed to update notifications: $e');
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                    content: Text('Não foi possível salvar agora.')));
                              }
                            },
                          ),
                        ],
                      ),
                      if (p.notificationEnabled) ...[
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: _parseTimeOrNow(p.notificationTime),
                              helpText: 'Escolha o horário do lembrete',
                            );
                            if (picked == null) return;
                            final hhmm = _formatTime(picked);
                            try {
                              await updateNotifications(enabled: true, time: hhmm);
                            } catch (e) {
                              debugPrint('Failed to update notification time: $e');
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                  content: Text('Não foi possível salvar o horário agora.')));
                            }
                          },
                          icon: Icon(Icons.schedule_rounded, color: cs.primary),
                          label: Text('Escolher horário', style: TextStyle(color: cs.onSurface)),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutePaths.paywall),
                  icon: Icon(Icons.workspace_premium_rounded, color: cs.primary),
                  label: Text('Ver assinatura Premium', style: TextStyle(color: cs.onSurface)),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => context.go(AppRoutePaths.tabsPrograms),
                  icon: Icon(Icons.auto_graph_rounded, color: cs.primary),
                  label: Text('Ver programas', style: TextStyle(color: cs.onSurface)),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () async {
                    try {
                      await SupabaseConfig.auth.signOut();
                    } catch (e) {
                      debugPrint('signOut failed: $e');
                    }
                    if (!context.mounted) return;
                    context.go(AppRoutePaths.onboardingWelcome);
                  },
                  icon: Icon(Icons.logout_rounded, color: cs.onPrimary),
                  label: Text('Sair da conta', style: TextStyle(color: cs.onPrimary)),
                ),
                const SizedBox(height: 12),
                Text('LGPD', style: text.titleSmall?.copyWith(color: cs.onSurface)),
                const SizedBox(height: 8),
                Text('Em Fase 12 vamos adicionar consentimento, termos e preferências com i18n.',
                    style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
              ],
            );
          },
          loading: () => const _LoadingBox(height: 210),
          error: (e, _) =>
              _ErrorCard(message: 'Não foi possível carregar sua conta.', details: e.toString()),
        ),
      ],
    );
  }

  String _formatSubStatus(String? raw) {
    switch (raw) {
      case 'premium':
        return 'Premium';
      case 'trial':
        return 'Teste';
      case 'expired':
        return 'Expirado';
      default:
        return 'Gratuito';
    }
  }

  TimeOfDay _parseTimeOrNow(String? hhmm) {
    final raw = hhmm?.trim();
    if (raw == null || raw.isEmpty) return TimeOfDay.now();
    final parts = raw.split(':');
    if (parts.length != 2) return TimeOfDay.now();
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return TimeOfDay.now();
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.name, required this.primaryGoal});

  final String name;
  final String? primaryGoal;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        gradient: AppBrandColors.heroGradient(cs),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: cs.onPrimary.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cs.onPrimary.withValues(alpha: 0.20)),
            ),
            child: Center(
              child: Text(_initials(name),
                  style:
                      text.titleMedium?.copyWith(color: cs.onPrimary, fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: text.titleLarge?.copyWith(color: cs.onPrimary, height: 1.1)),
                const SizedBox(height: 6),
                Text(
                    primaryGoal == null || primaryGoal!.isEmpty
                        ? 'Seu método. Seu ritmo. Seus dados.'
                        : 'Foco atual: ${primaryGoal!}',
                    style: text.bodySmall?.copyWith(color: cs.onPrimary.withValues(alpha: 0.92))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList(growable: false);
    if (parts.isEmpty) return 'U';
    final a = parts.first.characters.first.toUpperCase();
    final b = parts.length > 1 ? parts.last.characters.first.toUpperCase() : '';
    return '$a$b';
  }
}

class _SkeletonHero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9)),
      ),
      child: const _LoadingBox(height: 60),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.insights});

  final MoodInsights insights;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final bestCategory = (insights.bestCategory as String?) ?? 'sua prática';
    final recommendation = (insights.recommendationText as String?) ??
        'Continue registrando seu humor para receber recomendações mais precisas.';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: cs.primary.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.insights_rounded, color: cs.onPrimaryContainer),
              const SizedBox(width: 8),
              Expanded(
                  child: Text('Insight da semana',
                      style: text.titleSmall?.copyWith(color: cs.onPrimaryContainer))),
            ],
          ),
          const SizedBox(height: 8),
          Text(recommendation,
              style: text.bodyMedium?.copyWith(color: cs.onPrimaryContainer, height: 1.45)),
          const SizedBox(height: 8),
          Text('Categoria em destaque: $bestCategory',
              style:
                  text.labelSmall?.copyWith(color: cs.onPrimaryContainer.withValues(alpha: 0.9))),
        ],
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Text(label, style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
        const SizedBox(width: 10),
        Expanded(
            child: Text(value,
                style: text.bodyMedium?.copyWith(color: cs.onSurface),
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}

class _LoadingStatCard extends StatelessWidget {
  const _LoadingStatCard();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9)),
      ),
      child: const _LoadingBox(height: 40),
    );
  }
}

class _LoadingBox extends StatelessWidget {
  const _LoadingBox({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: height,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          height: 12,
          width: 140,
          decoration: BoxDecoration(
            color: cs.outlineVariant.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}

class _ErrorInline extends StatelessWidget {
  const _ErrorInline({required this.message, required this.details});

  final String message;
  final String details;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message, style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
        if (kDebugMode) ...[
          const SizedBox(height: 6),
          Text(details,
              style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant.withValues(alpha: 0.8))),
        ],
      ],
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.details});

  final String message;
  final String details;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9)),
      ),
      child: _ErrorInline(message: message, details: details),
    );
  }
}
