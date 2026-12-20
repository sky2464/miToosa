import 'dart:async';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'data/dev_flags.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'theme/design_system.dart';
import 'app/root_app_router.dart';
import 'data/player_progress_provider.dart';

import 'data/hive_persistence_provider.dart';
import 'core/audio_service.dart';
import 'core/content_provider.dart';
import 'core/haptics_service.dart';
import 'core/music_service.dart';
import 'core/visual_effects_service.dart';
import 'data/telemetry_provider.dart';
import 'core/analytics_consent_service.dart';
import 'core/crash_diagnostics_service.dart';
import 'core/crash_reporter.dart';
import 'core/error_boundary.dart';
import 'data/audio_preferences_repository.dart';
import 'data/privacy_preferences_repository.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ContentProvider().init();
  await DevFlags.load();
  await HivePersistenceProvider().init();

  final privacyRepo =
      await SharedPreferencesPrivacyPreferencesRepository.create();
  bindPrivacyPreferencesRepository(privacyRepo);

  // BL-34: persisted Sound FX / Music / Haptics toggles — apply before the
  // first frame so playback services honor the player's saved choices.
  final audioRepo = await SharedPreferencesAudioPreferencesRepository.create();
  bindAudioPreferencesRepository(audioRepo);
  final audioPrefs = await audioRepo.load();
  AudioService().enabled = audioPrefs.soundEnabled;
  MusicService().enabled = audioPrefs.musicEnabled;
  HapticsService().enabled = audioPrefs.hapticsEnabled;
  VisualEffectsService().enabled = audioPrefs.visualEffectsEnabled;

  final crashReporter = kFirebaseEnabled
      ? FirebaseCrashReporter(FirebaseCrashlytics.instance)
      : NoopCrashReporter();
  bindCrashReporter(crashReporter);

  if (kFirebaseEnabled) {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    final consentService = AnalyticsConsentService(
      FirebaseAnalyticsConsentAdapter(),
    );
    await bootstrapAnalyticsConsent(
      preferences: privacyRepo,
      consentService: consentService,
    );
    final crashDiagnostics = CrashDiagnosticsService(
      FirebaseCrashDiagnosticsAdapter(),
    );
    await bootstrapCrashDiagnostics(
      preferences: privacyRepo,
      diagnosticsService: crashDiagnostics,
      reporter: crashReporter,
    );
    installErrorBoundary(crashReporter);
    if (kDebugMode) {
      final analytics = FirebaseAnalytics.instance;
      debugPrint(
        'Firebase Analytics configured for ${DefaultFirebaseOptions.ios.appId}',
      );
      // Delay to give the native SDK time to apply Consent and Collection enablement
      Future.delayed(const Duration(seconds: 3), () async {
        debugPrint('Sending initial Firebase debug ping...');
        await analytics.logEvent(
          name: 'mitoosa_debug_ping',
          parameters: const {'source': 'main'},
        );
        final appInstanceId = await analytics.appInstanceId;
        debugPrint('Firebase appInstanceId: $appInstanceId');

        // Start a periodic pulse to provide a steady stream of events in DebugView
        Timer.periodic(const Duration(seconds: 15), (timer) async {
          debugPrint('Sending periodic Firebase debug pulse...');
          await analytics.logEvent(
            name: 'mitoosa_debug_pulse',
            parameters: {'tick': timer.tick},
          );
        });
      });
    }
  }

  runApp(const ProviderScope(child: MiToosaApp()));
}

class MiToosaApp extends ConsumerWidget {
  const MiToosaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(playerProgressProvider);
    final themeMode = progressAsync.maybeWhen(
      data: (p) => _themeModeFromOverride(p.themeModeOverride),
      orElse: () => ThemeMode.system,
    );

    return MaterialApp(
      title: 'miToosa',
      theme: AethericPulseLight.lightTheme,
      darkTheme: AethericPulseDark.themeData,
      themeMode: themeMode,
      debugShowCheckedModeBanner: false,
      home: const RootAppRouter(),
    );
  }

  static ThemeMode _themeModeFromOverride(int? override) {
    switch (override) {
      case 1:
        return ThemeMode.light;
      case 2:
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
