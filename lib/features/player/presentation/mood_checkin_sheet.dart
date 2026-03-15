import 'package:flutter/material.dart';

class MoodCheckInSheet extends StatefulWidget {
  const MoodCheckInSheet({super.key});

  static Future<int?> show(BuildContext context) {
    return showModalBottomSheet<int?>(
      context: context,
      isScrollControlled: false,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (context) => const MoodCheckInSheet(),
    );
  }

  @override
  State<MoodCheckInSheet> createState() => _MoodCheckInSheetState();
}

class _MoodCheckInSheetState extends State<MoodCheckInSheet> {
  int? _value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    Widget moodChip({required int value, required String label, required IconData icon}) {
      final selected = _value == value;
      return Expanded(
        child: InkWell(
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => _value = value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              color: selected ? cs.primaryContainer : cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: selected ? cs.primary : cs.outlineVariant.withValues(alpha: 0.35)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: selected ? cs.primary : cs.onSurfaceVariant, size: 20),
                const SizedBox(height: 6),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium
                        ?.copyWith(color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Como você está se sentindo agora?',
              style: text.titleMedium?.copyWith(color: cs.onSurface)),
          const SizedBox(height: 6),
          Text('Esse check-in é rápido e melhora suas recomendações.',
              style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4)),
          const SizedBox(height: 14),
          Row(
            children: [
              moodChip(value: 1, label: 'Ruim', icon: Icons.sentiment_very_dissatisfied_rounded),
              const SizedBox(width: 10),
              moodChip(value: 2, label: 'Ok', icon: Icons.sentiment_dissatisfied_rounded),
              const SizedBox(width: 10),
              moodChip(value: 3, label: 'Bem', icon: Icons.sentiment_satisfied_rounded),
              const SizedBox(width: 10),
              moodChip(value: 4, label: 'Ótimo', icon: Icons.sentiment_very_satisfied_rounded),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  child: Text('Pular', style: TextStyle(color: cs.onSurface)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _value == null ? null : () => Navigator.of(context).pop(_value),
                  child: Text('Salvar', style: TextStyle(color: cs.onPrimary)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
