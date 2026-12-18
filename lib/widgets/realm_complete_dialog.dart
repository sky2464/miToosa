import 'package:flutter/material.dart';

import '../core/content/realm_catalog.dart';
import 'confetti_burst.dart';

/// Celebration shown once when a realm is cleared (ported from iToosa's
/// `WorldCompleteView`).
Future<void> showRealmCompleteDialog(
  BuildContext context, {
  required Realm realm,
  Realm? next,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => Stack(
      children: [
        AlertDialog(
          icon: Text(realm.icon, style: const TextStyle(fontSize: 40)),
          title: Text('${realm.name} cleared!', textAlign: TextAlign.center),
          content: Text(
            next == null
                ? 'You have cleared every realm. Amazing work.'
                : '${next.name} is now unlocked.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Continue'),
            ),
          ],
        ),
        const Positioned.fill(child: ConfettiBurst()),
      ],
    ),
  );
}
