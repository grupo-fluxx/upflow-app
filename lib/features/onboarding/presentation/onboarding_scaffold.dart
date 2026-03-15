import 'package:flutter/material.dart';

class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold(
      {super.key, required this.title, required this.subtitle, required this.body, this.bottom});

  final String title;
  final String subtitle;
  final Widget body;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [cs.primary.withValues(alpha: 0.14), cs.surface, cs.surface])),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  children: [
                    Text(title, style: text.headlineSmall?.copyWith(color: cs.onSurface)),
                    const SizedBox(height: 8),
                    Text(subtitle,
                        style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.5)),
                    const SizedBox(height: 20),
                    body,
                  ],
                ),
              ),
              if (bottom != null)
                Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 20), child: bottom!),
            ],
          ),
        ),
      ),
    );
  }
}
