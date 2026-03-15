import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/player/application/audio_player_controller.dart';

class MiniPlayerBar extends ConsumerWidget {
  const MiniPlayerBar({super.key, this.bottomPadding = 0});

  final double bottomPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(audioPlayerControllerProvider);
    final meta = ui.current;
    if (meta == null) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final duration = ui.duration.inMilliseconds <= 0 ? 1 : ui.duration.inMilliseconds;
    final value = (ui.position.inMilliseconds / duration).clamp(0.0, 1.0);

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + bottomPadding),
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
          ),
          child: InkWell(
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            onTap: () => context.push(AppRoutePaths.session.replaceFirst(':id', meta.sessionId)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 3,
                    backgroundColor: cs.outlineVariant.withValues(alpha: 0.35),
                    valueColor: AlwaysStoppedAnimation(cs.primary),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                            color: cs.primaryContainer, borderRadius: BorderRadius.circular(14)),
                        child: Icon(Icons.graphic_eq_rounded, color: cs.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(meta.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleSmall?.copyWith(color: cs.onSurface)),
                            const SizedBox(height: 2),
                            Text(meta.narrator ?? 'Em reprodução',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: ui.isPlaying ? 'Pausar' : 'Tocar',
                        onPressed: () => ref.read(audioPlayerControllerProvider.notifier).toggle(),
                        icon: Icon(ui.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            color: cs.onSurface),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
