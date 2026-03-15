import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/analytics/analytics_events.dart';
import 'package:upflow_1/core/analytics/analytics_providers.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/programs/data/program_providers.dart';
import 'package:upflow_1/features/paywall/data/paywall_providers.dart';
import 'package:upflow_1/supabase/supabase_config.dart';
import 'package:upflow_1/features/programs/data/program_repository.dart';
import 'package:upflow_1/theme.dart';

class ProgramDetailsPage extends ConsumerWidget {
  const ProgramDetailsPage({super.key, required this.programId});

  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final programAsync = ref.watch(programByIdProvider(programId));
    final scheduleAsync = ref.watch(programScheduleProvider(programId));
    final statusAsync = ref.watch(userProgramStatusProvider(programId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(Icons.arrow_back_rounded, color: cs.onSurface),
        ),
        title: Text('Programa', style: text.titleMedium?.copyWith(color: cs.onSurface)),
      ),
      body: programAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => _ErrorBody(
            title: 'Não foi possível carregar o programa.',
            details: e.toString(),
            onRetry: () => ref.invalidate(programByIdProvider(programId))),
        data: (program) {
          return scheduleAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => _ErrorBody(
                title: 'Não foi possível carregar as sessões do programa.',
                details: e.toString(),
                onRetry: () => ref.invalidate(programScheduleProvider(programId))),
            data: (schedule) {
              final userStatus = statusAsync.asData?.value;
              final currentDay = userStatus?.currentDay ?? 1;
              final status = userStatus?.status;

              final next = _pickNextSession(schedule, currentDay);

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                children: [
                  _ProgramHeaderCard(program: program),
                  const SizedBox(height: 14),
                  _ProgramCtas(
                    program: program,
                    status: status,
                    currentDay: currentDay,
                    hasSchedule: schedule.isNotEmpty,
                    onStartOrContinue: next == null
                        ? null
                        : () async {
                            if (program.accessType == 'paid') {
                              _showComingSoonPurchase(context);
                              return;
                            }

                            if (program.accessType == 'subscription') {
                              final premium = await ref.read(isPremiumProvider.future);
                              if (!premium) {
                                if (!context.mounted) return;
                                final ok = await context.push<bool>(AppRoutePaths.paywall);
                                if (ok != true) return;
                              }
                            }

                            await _ensureStarted(ref, program.id);
                            if (!context.mounted) return;
                            context.push(
                              AppRoutePaths.session.replaceFirst(':id', next.session.id),
                              extra: {'programId': program.id, 'source': 'program'},
                            );
                          },
                    onUnlock: () => _showComingSoonPurchase(context),
                  ),
                  const SizedBox(height: 18),
                  Text('Sessões', style: text.titleMedium?.copyWith(color: cs.onSurface)),
                  const SizedBox(height: 10),
                  ...schedule.map((entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ProgramScheduleTile(
                          entry: entry,
                          isNext: entry.dayNumber == currentDay,
                          onTap: () async {
                            if (program.accessType == 'paid') {
                              _showComingSoonPurchase(context);
                              return;
                            }

                            if (program.accessType == 'subscription') {
                              final premium = await ref.read(isPremiumProvider.future);
                              if (!premium) {
                                if (!context.mounted) return;
                                final ok = await context.push<bool>(AppRoutePaths.paywall);
                                if (ok != true) return;
                              }
                            }

                            await _ensureStarted(ref, program.id);
                            if (!context.mounted) return;
                            context.push(
                              AppRoutePaths.session.replaceFirst(':id', entry.session.id),
                              extra: {'programId': program.id, 'source': 'program'},
                            );
                          },
                        ),
                      )),
                  const SizedBox(height: 10),
                  if ((program.scienceNote ?? '').trim().isNotEmpty) ...[
                    Text('Nota científica', style: text.titleMedium?.copyWith(color: cs.onSurface)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.85))),
                      child: Text(program.scienceNote!,
                          style:
                              text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.5)),
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}

ProgramScheduleEntry? _pickNextSession(List<ProgramScheduleEntry> schedule, int currentDay) {
  for (final e in schedule) {
    if (e.isBonus) continue;
    if (e.dayNumber == currentDay) return e;
  }
  if (schedule.isEmpty) return null;
  return schedule.first;
}

Future<void> _ensureStarted(WidgetRef ref, String programId) async {
  final repo = ref.read(programRepositoryProvider);
  final uid = SupabaseConfig.auth.currentUser?.id;
  if (uid == null) return;
  await ref.read(analyticsServiceProvider).capture(
    AnalyticsEvents.programStartOrResume,
    properties: {'program_id': programId},
  );
  await repo.startOrResumeProgram(userId: uid, programId: programId);
  ref.invalidate(userProgramStatusProvider(programId));
}

void _showComingSoonPurchase(BuildContext context) {
  showModalBottomSheet(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) {
      final cs = Theme.of(context).colorScheme;
      final text = Theme.of(context).textTheme;

      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                    child: Text('Compra avulsa',
                        style: text.titleLarge?.copyWith(color: cs.onSurface))),
                IconButton(
                    onPressed: () => context.pop(),
                    icon: Icon(Icons.close_rounded, color: cs.onSurface)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
                'O fluxo de compra (RevenueCat/Hotmart) entra na Fase 9. Por enquanto, a UI já está pronta para encaixar o paywall.',
                style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.5)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.pop(),
              child: Text('Entendi', style: TextStyle(color: cs.onPrimary)),
            ),
          ],
        ),
      );
    },
  );
}

class _ProgramHeaderCard extends StatelessWidget {
  const _ProgramHeaderCard({required this.program});

  final ProgramRecord program;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cs.primaryContainer, cs.surfaceContainerHighest],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(program.methodPillar ?? 'Método',
              style: text.labelLarge?.copyWith(color: cs.onPrimaryContainer)),
          const SizedBox(height: 10),
          Text(program.title, style: text.titleLarge?.copyWith(color: cs.onSurface)),
          if ((program.subtitle ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(program.subtitle!,
                style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4)),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _InfoPill(
                  icon: Icons.calendar_month_rounded,
                  label: program.durationDays == null ? 'Trilha' : '${program.durationDays} dias'),
              if (program.totalSessions != null)
                _InfoPill(
                    icon: Icons.queue_music_rounded, label: '${program.totalSessions} sessões'),
              if ((program.difficulty ?? '').isNotEmpty)
                _InfoPill(icon: Icons.speed_rounded, label: program.difficulty!),
            ],
          ),
          if ((program.description ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(program.description!,
                style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.5)),
          ],
        ],
      ),
    );
  }
}

class _ProgramCtas extends StatelessWidget {
  const _ProgramCtas(
      {required this.program,
      required this.status,
      required this.currentDay,
      required this.hasSchedule,
      required this.onStartOrContinue,
      required this.onUnlock});

  final ProgramRecord program;
  final String? status;
  final int currentDay;
  final bool hasSchedule;
  final VoidCallback? onStartOrContinue;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final isPaid = program.accessType == 'paid';

    final mainLabel = status == null
        ? 'Começar programa'
        : (status == 'completed' ? 'Repetir do início' : 'Continuar • Dia $currentDay');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: hasSchedule ? onStartOrContinue : null,
          style: FilledButton.styleFrom(backgroundColor: cs.primary, foregroundColor: cs.onPrimary),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.play_arrow_rounded, color: cs.onPrimary),
              const SizedBox(width: 8),
              Text(mainLabel, style: TextStyle(color: cs.onPrimary)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.85))),
          child: Row(
            children: [
              Icon(isPaid ? Icons.lock_rounded : Icons.workspace_premium_rounded,
                  color: cs.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isPaid
                      ? 'Este programa é compra avulsa.'
                      : 'Este programa está incluído na assinatura.',
                  style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
                ),
              ),
              const SizedBox(width: 10),
              if (isPaid)
                OutlinedButton(
                  onPressed: onUnlock,
                  child: Text('Desbloquear', style: TextStyle(color: cs.onSurface)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProgramScheduleTile extends StatelessWidget {
  const ProgramScheduleTile(
      {super.key, required this.entry, required this.isNext, required this.onTap});

  final ProgramScheduleEntry entry;
  final bool isNext;
  final VoidCallback onTap;

  String _fmt(int seconds) {
    final m = (seconds / 60).round();
    return '${m}min';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
              color: isNext
                  ? cs.primary.withValues(alpha: 0.35)
                  : cs.outlineVariant.withValues(alpha: 0.85)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isNext ? cs.primaryContainer : cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  '${entry.dayNumber}',
                  style: text.titleSmall
                      ?.copyWith(color: isNext ? cs.onPrimaryContainer : cs.onSurfaceVariant),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.session.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(color: cs.onSurface)),
                  const SizedBox(height: 4),
                  Text(
                    '${entry.session.type} • ${_fmt(entry.session.durationSeconds)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(Icons.chevron_right_rounded, color: cs.outline),
          ],
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.85))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: cs.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(label, style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.title, required this.details, required this.onRetry});

  final String title;
  final String details;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: AppSpacing.paddingLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleMedium?.copyWith(color: cs.onSurface)),
          const SizedBox(height: 8),
          Text(details, style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4)),
          const SizedBox(height: 16),
          FilledButton(
              onPressed: onRetry,
              child: Text('Tentar novamente', style: TextStyle(color: cs.onPrimary))),
        ],
      ),
    );
  }
}
