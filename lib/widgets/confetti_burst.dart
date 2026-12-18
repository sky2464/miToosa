import 'dart:math';

import 'package:flutter/material.dart';

import '../core/models/shape_item.dart';
import '../theme/mitoosa_accessibility.dart';

/// One-shot confetti fall for reward moments (ported from iToosa's
/// `ConfettiView`). Draws nothing when the user prefers reduced motion, and
/// is excluded from semantics and hit-testing.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({
    super.key,
    this.particleCount = 48,
    this.seed,
    this.colors,
  });

  /// Palette override (cosmetics); the shape colours when null.
  final List<Color>? colors;

  final int particleCount;

  /// Fixed seed for repeatable layouts (tests); random when null.
  final int? seed;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2500),
  );
  late final List<_Piece> _pieces;

  @override
  void initState() {
    super.initState();
    final rng = Random(widget.seed);
    final colors =
        widget.colors ?? [for (final c in ShapeColor.values) c.value];
    _pieces = List.generate(
      widget.particleCount,
      (_) => _Piece.random(rng, colors),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MiToosaAccessibility.prefersReducedMotion(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating && !_controller.isCompleted) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MiToosaAccessibility.prefersReducedMotion(context)) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            size: Size.infinite,
            painter: _ConfettiPainter(_pieces, _controller.value),
          ),
        ),
      ),
    );
  }
}

class _Piece {
  _Piece(
    this.x,
    this.startY,
    this.size,
    this.rotation,
    this.wobble,
    this.color,
  );

  factory _Piece.random(Random r, List<Color> colors) => _Piece(
    r.nextDouble(),
    -r.nextDouble() * 0.3,
    6 + r.nextDouble() * 6,
    r.nextDouble() * 2 * pi,
    r.nextDouble() * 2 - 1,
    colors[r.nextInt(colors.length)],
  );

  final double x;
  final double startY;
  final double size;
  final double rotation;
  final double wobble;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.t);

  final List<_Piece> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final eased = Curves.easeIn.transform(t);
    for (final p in pieces) {
      final dx = p.x * size.width + p.wobble * 30 * sin(t * pi * 2);
      final dy = (p.startY + eased * 1.2) * size.height;
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(p.rotation + t * 2 * pi);
      final paint = Paint()
        ..color = p.color.withValues(alpha: (1 - t).clamp(0.0, 1.0));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.5,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
