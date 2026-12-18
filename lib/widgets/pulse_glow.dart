import 'package:flutter/material.dart';

import '../theme/mitoosa_accessibility.dart';

/// Gently pulses [child] three times while [active], then settles (so it
/// never blocks `pumpAndSettle` or drains battery). Static when the user prefers
/// reduced motion. Used for streak milestone badges.
class PulseGlow extends StatefulWidget {
  const PulseGlow({super.key, required this.child, this.active = true});

  final Widget child;
  final bool active;

  @override
  State<PulseGlow> createState() => _PulseGlowState();
}

class _PulseGlowState extends State<PulseGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PulseGlow old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final animate =
        widget.active && !MiToosaAccessibility.prefersReducedMotion(context);
    if (animate && !_c.isAnimating) {
      _c.repeat(reverse: true, count: 6); // three pulses, then settle
    } else if (!animate && _c.isAnimating) {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) => Transform.scale(
      scale: 1 + 0.06 * Curves.easeInOut.transform(_c.value),
      child: child,
    ),
  );
}
