import 'package:flutter/material.dart';
import 'package:upflow_1/features/profile/data/profile_repository.dart';

class MoodSparkline extends StatelessWidget {
  const MoodSparkline({super.key, required this.points, this.height = 88});

  final List<MoodPoint> points;
  final double height;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter:
            _MoodSparklinePainter(points: points, color: cs.primary, gridColor: cs.outlineVariant),
      ),
    );
  }
}

class _MoodSparklinePainter extends CustomPainter {
  _MoodSparklinePainter({required this.points, required this.color, required this.gridColor});

  final List<MoodPoint> points;
  final Color color;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paintGrid = Paint()
      ..color = gridColor.withValues(alpha: 0.6)
      ..strokeWidth = 1;

    // 5 níveis (1..5) -> desenha 4 linhas internas.
    for (int i = 1; i <= 4; i++) {
      final y = size.height * (i / 5);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paintGrid);
    }

    if (points.length < 2) {
      // Desenha um “ponto” central se tiver 1 item, para não parecer quebrado.
      if (points.isNotEmpty) {
        final p = Paint()..color = color;
        canvas.drawCircle(
            Offset(size.width * 0.5, _yForMood(points.first.mood, size.height)), 3.8, p);
      }
      return;
    }

    final minT = points.first.at.millisecondsSinceEpoch.toDouble();
    final maxT = points.last.at.millisecondsSinceEpoch.toDouble();
    final dt = (maxT - minT).abs() < 1 ? 1.0 : (maxT - minT);

    final path = Path();
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      final t = p.at.millisecondsSinceEpoch.toDouble();
      final x = ((t - minT) / dt) * size.width;
      final y = _yForMood(p.mood, size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;

    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = color.withValues(alpha: 0.10);

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(fillPath, fill);
    canvas.drawPath(path, stroke);

    final dot = Paint()..color = color;
    for (final p in points) {
      final t = p.at.millisecondsSinceEpoch.toDouble();
      final x = ((t - minT) / dt) * size.width;
      final y = _yForMood(p.mood, size.height);
      canvas.drawCircle(Offset(x, y), 3.2, dot);
    }
  }

  double _yForMood(int mood, double height) {
    final v = (mood.clamp(1, 5) - 1) / 4.0; // 0..1
    // 1 (ruim) embaixo, 5 (ótimo) em cima
    final y = height - (v * height);
    return y.clamp(0, height);
  }

  @override
  bool shouldRepaint(covariant _MoodSparklinePainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.color != color ||
      oldDelegate.gridColor != gridColor;
}
