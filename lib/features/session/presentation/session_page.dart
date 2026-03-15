import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/analytics/analytics_events.dart';
import 'package:upflow_1/core/analytics/analytics_providers.dart';
import 'package:upflow_1/features/player/application/audio_player_controller.dart';
import 'package:upflow_1/features/player/presentation/mood_checkin_sheet.dart';
import 'package:upflow_1/features/session/data/session_providers.dart';
import 'package:upflow_1/theme.dart';

class SessionPage extends ConsumerStatefulWidget {
  const SessionPage({super.key, required this.sessionId, this.programId, this.source});

  final String sessionId;
  final String? programId;
  final String? source;

  @override
  ConsumerState<SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends ConsumerState<SessionPage> {
  @override
  void initState() {
    super.initState();

    // Se o player marcar a sessão como concluída (fim do áudio), abrimos o check-in.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.listen<AudioPlayerUiState>(audioPlayerControllerProvider, (prev, next) async {
        final completedId = next.lastCompletedSessionId;
        if (!mounted) return;
        if (completedId == null) return;
        if (completedId != widget.sessionId) return;

        ref.read(audioPlayerControllerProvider.notifier).clearCompletionTrigger();

        final mood = await MoodCheckInSheet.show(context);
        if (!mounted) return;

        await ref
            .read(audioPlayerControllerProvider.notifier)
            .completeSession(moodAfter: mood, completed: true);
      });
    });
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${d.inHours > 0 ? '${d.inHours}:' : ''}$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final sessionAsync = ref.watch(sessionByIdProvider(widget.sessionId));
    final playerUi = ref.watch(audioPlayerControllerProvider);
    final player = ref.read(audioPlayerControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(Icons.close_rounded, color: cs.onSurface),
          tooltip: 'Fechar',
        ),
        title: Text('Sessão', style: text.titleMedium?.copyWith(color: cs.onSurface)),
      ),
      body: sessionAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Padding(
          padding: AppSpacing.paddingLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Não foi possível abrir a sessão.',
                  style: text.titleMedium?.copyWith(color: cs.onSurface)),
              const SizedBox(height: 8),
              Text(e.toString(),
                  style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4)),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => ref.invalidate(sessionByIdProvider(widget.sessionId)),
                child: Text('Tentar novamente', style: TextStyle(color: cs.onPrimary)),
              ),
            ],
          ),
        ),
        data: (session) {
          final meta = AudioSessionMeta(
            sessionId: session.id,
            title: session.title,
            audioUrl: session.audioUrl,
            thumbnailUrl: session.thumbnailUrl,
            narrator: session.narrator,
            type: session.type,
            category: session.category,
            programId: widget.programId,
            source: widget.source ?? 'catalog',
          );

          final isCurrent = playerUi.current?.sessionId == session.id;
          final duration = playerUi.duration;
          final position = playerUi.position;
          final durMs = duration.inMilliseconds <= 0 ? 1 : duration.inMilliseconds;
          final value = (position.inMilliseconds / durMs).clamp(0.0, 1.0);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            children: [
              Container(
                height: 168,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  gradient: AppBrandColors.heroGradient(cs),
                ),
                child: Center(
                  child: Icon(Icons.self_improvement_rounded, color: cs.onPrimary, size: 62),
                ),
              ),
              const SizedBox(height: 16),
              Text(session.title, style: text.titleLarge?.copyWith(color: cs.onSurface)),
              const SizedBox(height: 6),
              Text(
                session.narrator ?? 'Narrador',
                style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
              ),
              if ((session.description ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(session.description!,
                    style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.5)),
              ],
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
                ),
                child: Column(
                  children: [
                    Slider(
                      value: value,
                      onChanged: !isCurrent
                          ? null
                          : (v) {
                              final target =
                                  Duration(milliseconds: (v * duration.inMilliseconds).round());
                              player.seek(target);
                            },
                    ),
                    Row(
                      children: [
                        Text(_format(position),
                            style: text.labelMedium?.copyWith(color: cs.onSurfaceVariant)),
                        const Spacer(),
                        Text(_format(duration),
                            style: text.labelMedium?.copyWith(color: cs.onSurfaceVariant)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          tooltip: 'Voltar 15s',
                          onPressed: isCurrent ? player.rewind15 : null,
                          icon: Icon(Icons.replay_10_rounded,
                              color: isCurrent ? cs.onSurface : cs.outline),
                        ),
                        FilledButton(
                          onPressed: () async {
                            await ref.read(analyticsServiceProvider).capture(
                              AnalyticsEvents.sessionPlayTapped,
                              properties: {
                                'session_id': meta.sessionId,
                                'type': meta.type,
                                'category': meta.category,
                                'source': meta.source,
                                'program_id': meta.programId,
                              },
                            );
                            await player.load(meta);
                            await player.toggle();
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: cs.primary,
                            foregroundColor: cs.onPrimary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                  playerUi.isPlaying && isCurrent
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: cs.onPrimary),
                              const SizedBox(width: 8),
                              Text(playerUi.isPlaying && isCurrent ? 'Pausar' : 'Tocar',
                                  style: TextStyle(color: cs.onPrimary)),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Avançar 15s',
                          onPressed: isCurrent ? player.forward15 : null,
                          icon: Icon(Icons.forward_10_rounded,
                              color: isCurrent ? cs.onSurface : cs.outline),
                        ),
                      ],
                    ),
                    if ((playerUi.errorMessage ?? '').isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(playerUi.errorMessage!,
                          style: text.bodySmall?.copyWith(color: cs.error)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () async {
                  await player.pause();
                  final mood = await MoodCheckInSheet.show(context);
                  if (!mounted) return;
                  await player.completeSession(moodAfter: mood, completed: true);
                },
                child: Text('Concluir agora', style: TextStyle(color: cs.onSurface)),
              ),
            ],
          );
        },
      ),
    );
  }
}
