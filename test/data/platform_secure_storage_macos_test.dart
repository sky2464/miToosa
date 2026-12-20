import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/data/platform_secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

  // The data protection keychain needs a signing entitlement that local
  // macOS builds lack; writes fail with -34018 and the app never starts.
  test('macOS writes use the login keychain', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final calls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await PlatformSecureStorage().write(key: 'k', value: 'v');

    final options = (calls.single.arguments as Map)['options'] as Map;
    expect(options['usesDataProtectionKeychain'], 'false');
  });
}
