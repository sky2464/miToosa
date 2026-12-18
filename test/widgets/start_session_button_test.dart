import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/widgets/primary_button.dart';
import 'package:mitoosa/widgets/start_session_button.dart';

Widget _app(Widget child, {double width = 700}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(size: Size(width, 800)),
    child: Scaffold(
      body: SizedBox(width: width, child: child),
    ),
  ),
);

void main() {
  testWidgets('is capped at 360 wide and centred on wide screens', (
    tester,
  ) async {
    await tester.pumpWidget(_app(StartSessionButton(onPressed: () {})));
    final box = tester.getRect(find.byType(PrimaryButton));
    expect(box.width, 360);
    expect(box.center.dx, closeTo(350, 0.5));
  });

  testWidgets('fills a narrow screen and keeps a 44pt tap target', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(StartSessionButton(onPressed: () {}), width: 320),
    );
    final box = tester.getRect(find.byType(PrimaryButton));
    expect(box.width, 320);
    expect(box.height, greaterThanOrEqualTo(44));
  });

  testWidgets('does not overflow at 320pt with 2x text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(2),
          ),
          child: Scaffold(body: StartSessionButton(onPressed: () {})),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('has a play icon and an accessible label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(StartSessionButton(onPressed: () {})));
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    final node = tester.getSemantics(find.byType(PrimaryButton));
    expect(node.label, 'Start session');
    expect(node.flagsCollection.isButton, isTrue);
    handle.dispose();
  });

  testWidgets('every PrimaryButton keeps a 44pt minimum tap target', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const PrimaryButton(padding: EdgeInsets.zero, child: Text('x'))),
    );
    final box = tester.getRect(find.byType(PrimaryButton));
    expect(box.height, greaterThanOrEqualTo(44));
    expect(box.width, greaterThanOrEqualTo(44));
  });
}
