import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'content/catalog_validator.dart';
import 'content/realm_catalog.dart';
import 'models/gameplay_level.dart';
import 'models/puzzle.dart';
import 'engine/puzzle_generator.dart';
import 'tutorial/tutorial_repository.dart';

export 'content/catalog_validator.dart';
export 'content/realm_catalog.dart';
export 'tutorial/tutorial_definition.dart';
export 'tutorial/tutorial_repository.dart';

class TrackDefinition {
  final String id;
  final String name;
  final String subtitle;
  final PuzzleRule rule;
  final String icon;
  final String iconAsset;
  final int targetLevelCount;
  final String category;

  TrackDefinition({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.rule,
    this.icon = '🧩',
    this.iconAsset = '',
    this.targetLevelCount = 10,
    this.category = 'Default',
  });

  factory TrackDefinition.fromJson(Map<String, dynamic> json) {
    return TrackDefinition(
      id: json['id'],
      name: json['name'],
      subtitle: json['subtitle'],
      rule: PuzzleRule.values.firstWhere((e) => e.name == json['rule']),
      category: json['category'] ?? 'Default',
      icon: json['icon'] ?? '🧩',
      iconAsset: json['iconAsset'] as String? ?? '',
      targetLevelCount: (json['levelCount'] as int?) ?? 10,
    );
  }
}

class ContentProvider {
  static final ContentProvider _instance = ContentProvider._internal();
  factory ContentProvider() => _instance;
  ContentProvider._internal();

  /// BL-42: one free game = one five-puzzle session (shortened only at track end).
  static const int puzzlesPerSession = 5;

  List<TrackDefinition> tracks = [];
  RealmCatalog realms = RealmCatalog(const []);
  final PuzzleGenerator _generator = PuzzleGenerator();
  final TutorialRepository tutorials = TutorialRepository();

  Future<void> init() async {
    final String jsonString = await rootBundle.loadString(
      'assets/content/worlds.json',
    );
    final List<dynamic> jsonList = jsonDecode(jsonString);
    tracks = jsonList.map((e) {
      final map = e as Map<String, dynamic>;
      CatalogValidator.validateTrackRecord(map);
      return TrackDefinition.fromJson(map);
    }).toList();
    CatalogValidator.validateTracks(tracks);
    realms = RealmCatalog.parse(
      await rootBundle.loadString('assets/content/realms.json'),
    )..validate(tracks.map((t) => t.id));
    await tutorials.loadFromAsset('assets/content/tutorials.json');
    tutorials.validateAgainstTracks(tracks);
  }

  /// Resolved icon asset for a track (BL-24 AC-007).
  String iconAssetForTrack(TrackDefinition track) {
    if (track.iconAsset.isNotEmpty) return track.iconAsset;
    return 'assets/images/icons/track_memory.png';
  }

  /// Procedural level builder with progressive difficulty.
  ///
  /// For tracks with ≤15 levels the original ramp applies.
  /// For expanded tracks (50 levels) the ramp is gentler so early levels
  /// stay accessible while later levels still challenge.
  GameplayLevel buildLevelForTrack(TrackDefinition track, int levelIndex) {
    final int shapeCount;
    final int colorCount;
    final int choiceCount;

    if (track.targetLevelCount > 15) {
      // Gentler ramp for 50-level tracks
      shapeCount = (3 + (levelIndex / 12).floor()).clamp(3, 10);
      colorCount = (2 + (levelIndex / 18).floor()).clamp(2, 8);
      choiceCount = (3 + (levelIndex / 20).floor()).clamp(3, 8);
    } else {
      // Original ramp for shorter tracks
      shapeCount = (3 + (levelIndex / 8).floor()).clamp(3, 10);
      colorCount = (2 + (levelIndex / 12).floor()).clamp(2, 8);
      choiceCount = (3 + (levelIndex / 15).floor()).clamp(3, 8);
    }

    final difficulty = DifficultyParameters(
      shapeCount: shapeCount,
      colorCount: colorCount,
      choiceCount: choiceCount,
    );

    final puzzle = _generator.generate(
      rule: track.rule,
      difficulty: difficulty,
    );

    final successMessages = [
      'Nice one! ✨',
      'Well played! 🎯',
      'Correct! ✅',
      'Sharp thinking! 💡',
      'Great pattern spotting! 🔍',
      'On a roll! 🔥',
    ];
    final messageIdx = Random.secure().nextInt(successMessages.length);

    return GameplayLevel(
      title: '${track.name} — Lvl ${levelIndex + 1}',
      puzzle: puzzle,
      hint: puzzle.prompt,
      successMessage: successMessages[messageIdx],
      retryMessage: 'Try again, build that memory! 💭',
      perfectScore: 100 + (levelIndex * 10),
    );
  }
}
