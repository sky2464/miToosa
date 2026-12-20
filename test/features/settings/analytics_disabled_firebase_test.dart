import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/data/privacy_preferences_repository.dart';
import 'package:mitoosa/features/settings/analytics_privacy_controller.dart';

void main() {
  // FIREBASE_ENABLED is off by default, so no Firebase app exists here.
  test('analytics preference works when Firebase is disabled', () async {
    final preferences = FakePrivacyPreferencesRepository();
    final container = ProviderContainer(
      overrides: [
        privacyPreferencesRepositoryProvider.overrideWithValue(preferences),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(analyticsPrivacyControllerProvider);
    await controller.setEnabled(false);

    expect(await controller.loadEnabled(), isFalse);
  });
}
