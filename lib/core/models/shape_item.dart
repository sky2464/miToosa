import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'puzzle.dart';

/// Color palette for shapes in puzzles.
enum ShapeColor {
  purple(Color(0xFF7B2CBF), 'Purple', 'Pu'),
  blue(Color(0xFF3A86FF), 'Blue', 'Bl'),
  teal(Color(0xFF00B4D8), 'Teal', 'Te'),
  orange(Color(0xFFFF8800), 'Orange', 'Or'),
  pink(Color(0xFFFF006E), 'Pink', 'Pk'),
  green(Color(0xFF06D6A0), 'Green', 'Gr'),
  red(Color(0xFFEF233C), 'Red', 'Rd'),
  yellow(Color(0xFFFFBE0B), 'Yellow', 'Ye');

  final Color value;
  final String label;

  /// Unique two-letter code drawn on shapes so color is never the only cue
  /// (BL-47 color-vision accommodation).
  final String code;
  const ShapeColor(this.value, this.label, this.code);
}

/// Fill style for shapes.
enum ShapeFill { filled, outlined, striped }

/// A single shape element with shape type, color, and fill.
class ShapeItem extends Equatable {
  final Shape shape;
  final ShapeColor color;
  final ShapeFill fill;

  const ShapeItem({
    required this.shape,
    this.color = ShapeColor.purple,
    this.fill = ShapeFill.filled,
  });

  ShapeItem copyWith({Shape? shape, ShapeColor? color, ShapeFill? fill}) {
    return ShapeItem(
      shape: shape ?? this.shape,
      color: color ?? this.color,
      fill: fill ?? this.fill,
    );
  }

  /// Plain-language description, e.g. "Orange hexagon", for screen readers.
  String get description => '${color.label} ${shape.name}';

  @override
  List<Object?> get props => [shape, color, fill];
}
