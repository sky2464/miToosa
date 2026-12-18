import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/data/dev_flags.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the unlock flag is ignored in release builds', () {
    expect(DevFlags.resolve(releaseMode: true, flag: true), isFalse);
  });

  test('the unlock flag works in debug and profile builds', () {
    expect(DevFlags.resolve(releaseMode: false, flag: true), isTrue);
    expect(DevFlags.resolve(releaseMode: false, flag: false), isFalse);
  });

  test('turning the flag on persists nothing', () async {
    SharedPreferences.setMockInitialValues({});
    await DevFlags.setUnlockAll(true);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);
    expect(DevFlags.unlockAll, isTrue); // tests run in debug mode
    await DevFlags.setUnlockAll(false);
  });
}
