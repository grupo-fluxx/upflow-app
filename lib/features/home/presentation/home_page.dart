import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/home/data/home_providers.dart';
import 'package:upflow_1/features/session/data/session_providers.dart';
import 'package:upflow_1/features/session/data/session_repository.dart';
import 'package:upflow_1/theme.dart';

final _quickMicroProvider = FutureProvider<List<SessionRecord>>((ref) async {
  return ref
      .watch(sessionRepositoryProvider)
      .fetchList(type: 'micro', orderBy: 'created_at', descending: true, limit: 20);
});

final _popularMeditationProvider = FutureProvider<List<SessionRecord>>((ref) async {
  return ref
      .watch(sessionRepositoryProvider)
      .fetchList(type: 'meditation', orderBy: 'play_count', descending: true, limit: 20);
});

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _HomeTopRow(),
                  const SizedBox(height: 14),
                  _StreakStrip(colorScheme: cs),
                  const SizedBox(height: 16),
                  const _PlanCard(),
                  const SizedBox(height: 18),
                  const _SectionTitle(
                      title: 'Sessões rápidas',
                      subtitle: 'Micro-práticas de 30–90s para o seu dia'),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: _QuickMicroRail()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _SectionTitle(
                      title: 'Populares hoje', subtitle: 'O que mais está ajudando outras pessoas'),
                  SizedBox(height: 12),
                  _PopularList(),
                  SizedBox(height: 26),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeTopRow extends ConsumerWidget {
  const _HomeTopRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final profile = ref.watch(profileSummaryProvider);
    final greeting = profile.maybeWhen(
        data: (p) =>
            p.name?.trim().isNotEmpty == true ? 'Olá, ${p.name!.trim().split(' ').first}' : 'Olá',
        orElse: () => 'Olá');

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting, style: text.titleLarge?.copyWith(color: cs.onSurface)),
              const SizedBox(height: 4),
              Text('Seu plano de hoje em um só toque.',
                  style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.3)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _IconPillButton(
          icon: Icons.notifications_none_rounded,
          label: 'Alerts',
          onTap: () {
            // Fase 10 (OneSignal) entra depois.
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Notificações entram na Fase 10.')));
          },
        ),
      ],
    );
  }
}

class _IconPillButton extends StatelessWidget {
  const _IconPillButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7))),
        child: Icon(icon, color: cs.onSurface, size: 20),
      ),
    );
  }
}

class _StreakStrip extends ConsumerWidget {
  const _StreakStrip({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = colorScheme;
    final text = Theme.of(context).textTheme;

    final streak = ref.watch(streakSummaryProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: AppBrandColors.heroGradient(cs),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: streak.when(
        data: (s) {
          final current = s.currentStreak;
          final longest = s.longestStreak;
          return Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(16)),
                child:
                    const Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$current dias seguidos',
                        style: text.titleSmall?.copyWith(color: Colors.white)),
                    const SizedBox(height: 2),
                    Text('Recorde: $longest',
                        style:
                            text.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.85))),
                  ],
                ),
              ),
              Text('Streak',
                  style: text.labelMedium?.copyWith(color: Colors.white.withValues(alpha: 0.9))),
            ],
          );
        },
        loading: () => Row(
          children: [
            Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16))),
            const SizedBox(width: 12),
            Expanded(child: _ShimmerLine(color: Colors.white.withValues(alpha: 0.28))),
          ],
        ),
        error: (e, _) => Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
                child: Text('Não foi possível carregar sua sequência.',
                    style: text.bodySmall?.copyWith(color: Colors.white))),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends ConsumerWidget {
  const _PlanCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final plan = ref.watch(activePlanProvider);

    return plan.when(
      data: (p) {
        if (p == null) {
          return _EmptyPlanCard(onTap: () => context.go(AppRoutePaths.onboardingWelcome));
        }

        final day = p.currentDay.clamp(1, 21);
        final sessionId = p.sessionIdForDay(day);
        if (sessionId == null) {
          return _EmptyPlanCard(onTap: () => context.go(AppRoutePaths.onboardingWelcome));
        }

        final session = ref.watch(sessionByIdProvider(sessionId));

        return session.when(
          data: (s) {
            final minutes = (s.durationSeconds / 60).round();
            final badge = s.type == 'micro' ? 'Micro' : (s.type == 'sleep' ? 'Sono' : 'Mente');

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                            color: cs.primaryContainer, borderRadius: BorderRadius.circular(999)),
                        child: Text('Dia $day • $badge',
                            style: text.labelMedium?.copyWith(color: cs.onPrimaryContainer)),
                      ),
                      const Spacer(),
                      Text('${minutes}min',
                          style: text.labelMedium?.copyWith(color: cs.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(s.title,
                      style: text.titleMedium?.copyWith(color: cs.onSurface, height: 1.2)),
                  const SizedBox(height: 4),
                  Text(s.narrator?.isNotEmpty == true ? s.narrator! : 'Seu guia de hoje',
                      style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () =>
                              context.push(AppRoutePaths.session.replaceFirst(':id', s.id)),
                          icon: Icon(Icons.play_arrow_rounded, color: cs.onPrimary),
                          label: Text('Começar agora', style: TextStyle(color: cs.onPrimary)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _SmallOutlineIconButton(
                        tooltip: 'Ver detalhes',
                        icon: Icons.info_outline_rounded,
                        onTap: () => context.push(AppRoutePaths.session.replaceFirst(':id', s.id)),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
          loading: () => _LoadingPlanCard(),
          error: (e, _) => _ErrorPlanCard(message: 'Falha ao carregar sua sessão de hoje.'),
        );
      },
      loading: () => _LoadingPlanCard(),
      error: (e, _) => _ErrorPlanCard(message: 'Falha ao carregar seu plano.'),
    );
  }
}

class _EmptyPlanCard extends StatelessWidget {
  const _EmptyPlanCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return InkWell(
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9))),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: cs.primaryContainer, borderRadius: BorderRadius.circular(16)),
              child: Icon(Icons.auto_awesome_rounded, color: cs.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Crie seu plano de 21 dias',
                      style: text.titleSmall?.copyWith(color: cs.onSurface)),
                  const SizedBox(height: 4),
                  Text('Volte ao onboarding para gerar seu plano personalizado.',
                      style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _LoadingPlanCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: _ShimmerLine(color: cs.outlineVariant.withValues(alpha: 0.8))),
            const SizedBox(width: 10),
            _ShimmerLine(width: 46, color: cs.outlineVariant.withValues(alpha: 0.8))
          ]),
          const SizedBox(height: 12),
          _ShimmerLine(height: 18, color: cs.outlineVariant.withValues(alpha: 0.8)),
          const SizedBox(height: 8),
          _ShimmerLine(width: 160, color: cs.outlineVariant.withValues(alpha: 0.8)),
          const SizedBox(height: 14),
          _ShimmerLine(height: 44, color: cs.outlineVariant.withValues(alpha: 0.8)),
        ],
      ),
    );
  }
}

class _ErrorPlanCard extends StatelessWidget {
  const _ErrorPlanCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9))),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: cs.error),
          const SizedBox(width: 10),
          Expanded(
              child: Text(message,
                  style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35))),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text.titleMedium?.copyWith(color: cs.onSurface)),
        const SizedBox(height: 4),
        Text(subtitle, style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.35)),
      ],
    );
  }
}

class _QuickMicroRail extends ConsumerWidget {
  const _QuickMicroRail();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final list = ref.watch(_quickMicroProvider);

    return SizedBox(
      height: 148,
      child: list.when(
        data: (items) {
          if (items.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('Sem micro-práticas no catálogo ainda. (Seed da Fase 1)',
                  style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: items.length.clamp(0, 12),
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) => _QuickSessionCard(session: items[index]),
          );
        },
        loading: () => ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          itemCount: 4,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, __) => Container(
              width: 220,
              decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9)))),
        ),
        error: (e, _) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text('Falha ao carregar micro-práticas.',
              style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        ),
      ),
    );
  }
}

class _QuickSessionCard extends StatelessWidget {
  const _QuickSessionCard({required this.session});

  final SessionRecord session;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final minutes = (session.durationSeconds / 60).round().clamp(1, 99);

    return InkWell(
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: () => context.push(AppRoutePaths.session.replaceFirst(':id', session.id)),
      child: Container(
        width: 220,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                      color: cs.primaryContainer, borderRadius: BorderRadius.circular(14)),
                  child: Icon(Icons.bolt_rounded, color: cs.primary, size: 18),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(999)),
                  child: Text('${minutes}min',
                      style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(session.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall?.copyWith(color: cs.onSurface, height: 1.2)),
            const Spacer(),
            Row(
              children: [
                Text('Tocar', style: text.labelMedium?.copyWith(color: cs.primary)),
                const SizedBox(width: 6),
                Icon(Icons.play_arrow_rounded, color: cs.primary, size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularList extends ConsumerWidget {
  const _PopularList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final list = ref.watch(_popularMeditationProvider);

    return list.when(
      data: (items) {
        if (items.isEmpty)
          return Text('Sem sessões populares ainda.',
              style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant));

        return Column(
          children: [
            for (final s in items.take(6)) ...[
              _PopularRow(session: s),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
      loading: () => Column(
        children: List.generate(
            4, (i) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _ShimmerRow())),
      ),
      error: (e, _) => Text('Falha ao carregar populares.',
          style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
    );
  }
}

class _PopularRow extends StatelessWidget {
  const _PopularRow({required this.session});

  final SessionRecord session;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final minutes = (session.durationSeconds / 60).round().clamp(1, 99);

    return InkWell(
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: () => context.push(AppRoutePaths.session.replaceFirst(':id', session.id)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9))),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: cs.tertiaryContainer, borderRadius: BorderRadius.circular(16)),
              child: Icon(Icons.self_improvement_rounded, color: cs.tertiary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(color: cs.onSurface)),
                  const SizedBox(height: 2),
                  Text('${minutes}min • ${session.narrator ?? 'Guiado'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _SmallOutlineIconButton extends StatelessWidget {
  const _SmallOutlineIconButton({required this.tooltip, required this.icon, required this.onTap});

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9))),
          child: Icon(icon, color: cs.onSurface),
        ),
      ),
    );
  }
}

class _ShimmerLine extends StatefulWidget {
  const _ShimmerLine({required this.color, this.width, this.height = 14});

  final Color color;
  final double? width;
  final double height;

  @override
  State<_ShimmerLine> createState() => _ShimmerLineState();
}

class _ShimmerLineState extends State<_ShimmerLine> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final alpha = (0.55 + (_c.value * 0.35)).clamp(0.0, 1.0);
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
              color: widget.color.withValues(alpha: alpha),
              borderRadius: BorderRadius.circular(999)),
        );
      },
    );
  }
}

class _ShimmerRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9))),
      child: Row(
        children: [
          Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: cs.outlineVariant.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(16))),
          const SizedBox(width: 12),
          Expanded(child: _ShimmerLine(color: cs.outlineVariant.withValues(alpha: 0.7))),
        ],
      ),
    );
  }
}
