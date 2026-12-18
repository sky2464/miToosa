import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/content/realm_catalog.dart';
import 'package:mitoosa/data/realm_celebrations.dart';
import 'package:mitoosa/widgets/pulse_glow.dart';
import 'package:mitoosa/widgets/realm_complete_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final catalog = RealmCatalog.parse(
    File('assets/content/realms.json').readAsStringSync(),
  );
  Map<String, int> cleared(int realmIndex) => {
    for (final t in catalog.realms[realmIndex].trackIds)
      for (var i = 0; i < RealmCatalog.clearLevelsPerTrack; i++) '${t}_$i': 3,
  };

  test(
    'first run seeds existing clears silently, later clears are pending',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = await RealmCelebrations.load();
      expect(await store.pending(catalog, cleared(0)), isEmpty);
      final both = {...cleared(0), ...cleared(1)};
      final pending = await store.pending(catalog, both);
      expect(pending.map((r) => r.id), [catalog.realms[1].id]);
      await store.markCelebrated(catalog.realms[1]);
      expect(await store.pending(catalog, both), isEmpty);
    },
  );

  testWidgets('realm dialog shows the realm and the next unlock', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showRealmCompleteDialog(
              context,
              realm: catalog.realms[0],
              next: catalog.realms[1],
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Shape Garden cleared!'), findsOneWidget);
    expect(find.textContaining('Color Kingdom'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pump(const Duration(milliseconds: 3000));
  });

  testWidgets('PulseGlow animates only when active', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: PulseGlow(child: Text('x'))),
    );
    await tester.pump(const Duration(milliseconds: 500));
    final scale = tester.widget<Transform>(find.byType(Transform).first);
    expect(scale.transform.getMaxScaleOnAxis(), greaterThan(1.0));
    await tester.pumpWidget(
      const MaterialApp(home: PulseGlow(active: false, child: Text('x'))),
    );
    await tester.pump();
    final still = tester.widget<Transform>(find.byType(Transform).first);
    expect(still.transform.getMaxScaleOnAxis(), 1.0);
  });
}
