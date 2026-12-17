import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/models/puzzle.dart';
import 'package:mitoosa/core/models/shape_item.dart';
import 'package:mitoosa/widgets/shape_renderer.dart';

void main() {
  test('every ShapeColor has a unique non-color code', () {
    final codes = ShapeColor.values.map((c) => c.code).toSet();
    expect(codes.length, ShapeColor.values.length);
  });

  test('ShapeItem.description names color and shape', () {
    const item = ShapeItem(shape: Shape.hexagon, color: ShapeColor.orange);
    expect(item.description, 'Orange hexagon');
  });

  testWidgets('showColorCode draws the color code; default does not', (
    tester,
  ) async {
    const item = ShapeItem(shape: Shape.circle, color: ShapeColor.pink);
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(
          children: [
            ShapeRenderer(item: item, size: 44, showColorCode: true),
            ShapeRenderer(item: item, size: 44),
          ],
        ),
      ),
    );
    expect(find.text('Pk'), findsOneWidget);
  });
}
