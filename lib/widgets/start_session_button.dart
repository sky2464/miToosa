import 'package:flutter/material.dart';

import 'primary_button.dart';

/// The "Start session" call to action (BL-59 AC-006).
///
/// Capped at [maxWidth] and centred so it stays a button, not a banner, on
/// wide screens. Carries a play icon and an explicit accessible label.
class StartSessionButton extends StatelessWidget {
  const StartSessionButton({super.key, required this.onPressed});

  static const double maxWidth = 360;

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxWidth),
      child: PrimaryButton(
        fullWidth: true,
        onPressed: onPressed,
        semanticsLabel: 'Start session',
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.play_arrow_rounded),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'Start session',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
