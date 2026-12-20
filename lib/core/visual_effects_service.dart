import 'package:flutter/foundation.dart';

/// Global switch for decorative animation (animated backgrounds, floating
/// logo). Widgets listen to [listenable] and fall back to a static look when
/// disabled. Persisted via the audio/effects preferences repository.
class VisualEffectsService {
  static final VisualEffectsService _instance = VisualEffectsService._();
  factory VisualEffectsService() => _instance;
  VisualEffectsService._();

  final ValueNotifier<bool> _enabled = ValueNotifier<bool>(true);

  ValueListenable<bool> get listenable => _enabled;

  bool get enabled => _enabled.value;
  set enabled(bool value) => _enabled.value = value;
}
