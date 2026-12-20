import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/design_system.dart';

/// miToosa brand mark: a glowing hub with evenly spaced nodes, drawn in code
/// so it stays crisp at any size and centred in its box.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'miToosa logo',
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _BrandMarkPainter()),
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;

    // Soft glow disc.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AethericPulseDark.brandBlue.withValues(alpha: 0.35),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    const n = 5;
    final orbit = r * 0.68;
    final nodes = [
      for (var i = 0; i < n; i++)
        c +
            Offset(
                  cos(-pi / 2 + i * 2 * pi / n),
                  sin(-pi / 2 + i * 2 * pi / n),
                ) *
                orbit,
    ];

    final line = Paint()
      ..color = AethericPulseDark.brandBlue.withValues(alpha: 0.85)
      ..strokeWidth = r * 0.05
      ..strokeCap = StrokeCap.round;
    for (final p in nodes) {
      canvas.drawLine(c, p, line);
    }
    for (var i = 0; i < n; i++) {
      canvas.drawLine(
        nodes[i],
        nodes[(i + 1) % n],
        line..strokeWidth = r * 0.03,
      );
    }

    final nodePaint = Paint()..color = const Color(0xFF7FD4FF);
    for (final p in nodes) {
      canvas.drawCircle(p, r * 0.085, nodePaint);
    }

    canvas.drawCircle(c, r * 0.22, Paint()..color = const Color(0xFFB57BFF));
    canvas.drawCircle(c, r * 0.12, Paint()..color = const Color(0xFFF0E0FF));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
