import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/widgets/confetti_burst.dart';

void main() {
  testWidgets('paints and finishes without errors', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ConfettiBurst(seed: 1))),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 2000));
    expect(tester.takeException(), isNull);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('draws nothing when reduced motion is requested', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const Scaffold(body: ConfettiBurst(seed: 1)),
          ),
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(ConfettiBurst),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
  });
}
