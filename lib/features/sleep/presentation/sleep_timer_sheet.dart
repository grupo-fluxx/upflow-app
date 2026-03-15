import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upflow_1/features/player/application/audio_player_controller.dart';
import 'package:upflow_1/theme.dart';

class SleepTimerSheet extends ConsumerWidget {
  const SleepTimerSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const SleepTimerSheet(),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final ui = ref.watch(audioPlayerControllerProvider);

    final remaining = ui.sleepTimerRemaining;
    final active = remaining > Duration.zero;

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: cs.outlineVariant, borderRadius: BorderRadius.circular(99)),
              ),
            ),
            const SizedBox(height: 14),
            Text('Timer de sono', style: text.titleMedium?.copyWith(color: cs.onSurface)),
            const SizedBox(height: 6),
            Text(
              active
                  ? 'O áudio será pausado em ${(remaining.inMinutes).clamp(0, 999)} min.'
                  : 'Defina quando o áudio deve parar automaticamente.',
              style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _TimerChip(label: 'Desligado', minutes: null, isSelected: !active),
                _TimerChip(label: '5 min', minutes: 5),
                _TimerChip(label: '10 min', minutes: 10),
                _TimerChip(label: '15 min', minutes: 15),
                _TimerChip(label: '30 min', minutes: 30),
                _TimerChip(label: '45 min', minutes: 45),
                _TimerChip(label: '60 min', minutes: 60),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('Fechar', style: TextStyle(color: cs.onSurface)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerChip extends ConsumerWidget {
  const _TimerChip({required this.label, required this.minutes, this.isSelected});

  final String label;
  final int? minutes;
  final bool? isSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final ui = ref.watch(audioPlayerControllerProvider);

    final remaining = ui.sleepTimerRemaining;
    final activeMinutes = remaining > Duration.zero ? remaining.inMinutes : null;

    final selected = isSelected ?? (minutes != null && activeMinutes == minutes);

    return InkWell(
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      onTap: () {
        ref
            .read(audioPlayerControllerProvider.notifier)
            .setSleepTimer(minutes == null ? null : Duration(minutes: minutes!));
        Navigator.of(context).pop();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? cs.primaryContainer : cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
              color: selected
                  ? cs.primary.withValues(alpha: 0.35)
                  : cs.outlineVariant.withValues(alpha: 0.7)),
        ),
        child: Text(label,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(color: selected ? cs.onPrimaryContainer : cs.onSurface)),
      ),
    );
  }
}
