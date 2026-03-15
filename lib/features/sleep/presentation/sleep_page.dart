import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/player/application/audio_player_controller.dart';
import 'package:upflow_1/features/session/data/session_providers.dart';
import 'package:upflow_1/features/session/data/session_repository.dart';
import 'package:upflow_1/features/sleep/data/sleep_providers.dart';
import 'package:upflow_1/features/sleep/presentation/sleep_log_sheet.dart';
import 'package:upflow_1/features/sleep/presentation/sleep_timer_sheet.dart';
import 'package:upflow_1/theme.dart';

final _sleepStoriesProvider = FutureProvider<List<SessionRecord>>((ref) async {
  return ref
      .watch(sessionRepositoryProvider)
      .fetchList(type: 'sleep', orderBy: 'play_count', descending: true, limit: 20);
});

final _ambientSoundsProvider = FutureProvider<List<SessionRecord>>((ref) async {
  return ref
      .watch(sessionRepositoryProvider)
      .fetchList(type: 'ambient', orderBy: 'play_count', descending: true, limit: 20);
});

class SleepPage extends ConsumerWidget {
  const SleepPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final playerUi = ref.watch(audioPlayerControllerProvider);
    final remaining = playerUi.sleepTimerRemaining;

    return SafeArea(
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Sono', style: text.titleLarge?.copyWith(color: cs.onSurface)),
                            const SizedBox(height: 4),
                            Text('Desacelere. Histórias, sons e um ritual leve.',
                                style: text.bodyMedium
                                    ?.copyWith(color: cs.onSurfaceVariant, height: 1.3)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      _PillButton(
                        icon: Icons.timer_outlined,
                        label: remaining > Duration.zero ? '${remaining.inMinutes} min' : 'Timer',
                        onTap: () => SleepTimerSheet.show(context),
                      ),
                      const SizedBox(width: 10),
                      _PillButton(
                        icon: Icons.edit_note_rounded,
                        label: 'Log',
                        onTap: () => SleepLogSheet.show(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const _SleepHeroCard(),
                  const SizedBox(height: 18),
                  const _SectionTitle(
                      title: 'Histórias para dormir',
                      subtitle: 'Guiadas e calmantes para o seu wind-down'),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
              child: _SessionRail(
                  provider: _sleepStoriesProvider, icon: Icons.nightlight_round, badge: 'Sleep')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _SectionTitle(
                      title: 'Sons ambiente',
                      subtitle: 'Chuva, oceano e ruídos suaves para relaxar'),
                  SizedBox(height: 10),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
              child: _SessionRail(
                  provider: _ambientSoundsProvider, icon: Icons.waves_rounded, badge: 'Ambient')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  SizedBox(height: 4),
                  _RecentSleepLogsPanel(),
                  SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SleepHeroCard extends StatelessWidget {
  const _SleepHeroCard();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          gradient: AppBrandColors.sleepGradient(cs),
          borderRadius: BorderRadius.circular(AppRadius.xl)),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(18)),
            child: const Icon(Icons.bedtime_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Um descanso melhor começa agora',
                    style: text.titleSmall?.copyWith(color: Colors.white)),
                const SizedBox(height: 2),
                Text('Escolha uma história ou um som ambiente e deixe tocar.',
                    style: text.bodySmall
                        ?.copyWith(color: Colors.white.withValues(alpha: 0.88), height: 1.35)),
              ],
            ),
          ),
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
        Text(subtitle, style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.3)),
      ],
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.icon, required this.label, required this.onTap});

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
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: cs.onSurface, size: 18),
            const SizedBox(width: 8),
            Text(label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(color: cs.onSurface)),
          ],
        ),
      ),
    );
  }
}

class _SessionRail extends ConsumerWidget {
  const _SessionRail({required this.provider, required this.icon, required this.badge});

  final FutureProvider<List<SessionRecord>> provider;
  final IconData icon;
  final String badge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final async = ref.watch(provider);

    return SizedBox(
      height: 168,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7))),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: cs.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                    child: Text('Não foi possível carregar agora.',
                        style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant))),
              ],
            ),
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7))),
                child: Row(
                  children: [
                    Icon(Icons.inbox_rounded, color: cs.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text('Sem conteúdo ainda.',
                            style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant))),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final s = items[i];
              final minutes = (s.durationSeconds / 60).round();

              return InkWell(
                splashFactory: NoSplash.splashFactory,
                highlightColor: Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                onTap: () => context.push(AppRoutePaths.session.replaceFirst(':id', s.id)),
                child: Container(
                  width: 220,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                                color: cs.primaryContainer,
                                borderRadius: BorderRadius.circular(14)),
                            child: Icon(icon, color: cs.primary, size: 18),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(999)),
                            child: Text(badge,
                                style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(s.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall?.copyWith(color: cs.onSurface, height: 1.2)),
                      const SizedBox(height: 6),
                      Text('${minutes}min • ${s.narrator ?? 'Áudio'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                      const Spacer(),
                      Row(
                        children: [
                          Icon(Icons.play_circle_fill_rounded, color: cs.primary, size: 20),
                          const SizedBox(width: 8),
                          Text('Abrir', style: text.labelLarge?.copyWith(color: cs.onSurface)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _RecentSleepLogsPanel extends ConsumerWidget {
  const _RecentSleepLogsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final logs = ref.watch(recentSleepLogsProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                  child: Text('Últimas noites',
                      style: text.titleSmall?.copyWith(color: cs.onSurface))),
              TextButton(
                onPressed: () => SleepLogSheet.show(context),
                style: TextButton.styleFrom(foregroundColor: cs.primary),
                child: const Text('Registrar'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          logs.when(
            loading: () => Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(color: cs.outlineVariant, shape: BoxShape.circle)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text('Carregando…',
                          style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant))),
                ],
              ),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text('Não foi possível carregar seus logs.',
                  style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
            ),
            data: (items) {
              if (items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text('Registre sua primeira noite para ver estatísticas aqui.',
                      style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4)),
                );
              }

              String fmtDate(DateTime dt) =>
                  '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';

              final top = items.take(5).toList(growable: false);

              return Column(
                children: [
                  for (final l in top) ...[
                    _SleepLogRow(
                      date: fmtDate(l.date),
                      durationHours: l.wakeTime.difference(l.sleepTime).inMinutes / 60.0,
                      quality: l.quality,
                    ),
                    if (l != top.last) const SizedBox(height: 10),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SleepLogRow extends StatelessWidget {
  const _SleepLogRow({required this.date, required this.durationHours, required this.quality});

  final String date;
  final double durationHours;
  final int quality;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final hours = durationHours.isFinite ? durationHours : 0.0;
    final hText = '${hours.toStringAsFixed(1)}h';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6))),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration:
                BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(14)),
            child: Icon(Icons.bedtime_outlined, color: cs.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: text.titleSmall?.copyWith(color: cs.onSurface)),
                const SizedBox(height: 2),
                Text('$hText • qualidade $quality/5',
                    style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
        ],
      ),
    );
  }
}
