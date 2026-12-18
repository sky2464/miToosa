import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/content/catalog_validator.dart';
import 'package:mitoosa/core/content/realm_catalog.dart';

void main() {
  final catalog = RealmCatalog.parse(
    File('assets/content/realms.json').readAsStringSync(),
  );

  test('every shipped track is in exactly one realm', () {
    final ids = [for (var i = 1; i <= 30; i++) 'track_$i'];
    catalog.validate(ids);
    expect(catalog.realms.expand((r) => r.trackIds), hasLength(30));
  });

  test('first realm is unlocked, second is locked with no progress', () {
    expect(catalog.isUnlocked(catalog.realms[0], {}), isTrue);
    expect(catalog.isUnlocked(catalog.realms[1], {}), isFalse);
  });

  test('clearing a realm unlocks the next one', () {
    final stars = <String, int>{
      for (final t in catalog.realms[0].trackIds)
        for (var i = 0; i < RealmCatalog.clearLevelsPerTrack; i++) '${t}_$i': 3,
    };
    expect(catalog.isCleared(catalog.realms[0], stars), isTrue);
    expect(catalog.isUnlocked(catalog.realms[1], stars), isTrue);
    expect(catalog.isUnlocked(catalog.realms[2], stars), isFalse);
  });

  test('existing progress in a later realm is never locked out', () {
    expect(catalog.isUnlocked(catalog.realms[3], {'track_25_0': 2}), isTrue);
  });

  test('clearProgress is a fraction between 0 and 1', () {
    final r = catalog.realms[0];
    expect(catalog.clearProgress(r, {}), 0);
    expect(catalog.clearProgress(r, {'track_1_0': 1}), closeTo(1 / 9, 1e-9));
  });

  test('validate rejects a duplicated or missing track', () {
    final bad = RealmCatalog([
      const Realm(id: 'a', name: 'A', subtitle: '', icon: '', trackIds: ['t1']),
      const Realm(id: 'b', name: 'B', subtitle: '', icon: '', trackIds: ['t1']),
    ]);
    expect(() => bad.validate(['t1', 't2']), throwsFormatException);
  });

  test('realms.json passes the catalog validator', () {
    CatalogValidator.validateRealms(catalog.realms, [
      for (var i = 1; i <= 30; i++) 'track_$i',
    ]);
  });

  test('validator rejects missing, duplicated, unknown and empty realms', () {
    Realm r(String id, List<String> t) =>
        Realm(id: id, name: id, subtitle: '', icon: '', trackIds: t);
    void bad(List<Realm> realms) => expect(
      () => CatalogValidator.validateRealms(realms, ['t1', 't2']),
      throwsA(isA<CatalogValidationException>()),
    );
    bad([
      r('a', ['t1']),
    ]); // t2 missing
    bad([
      r('a', ['t1', 't2']),
      r('b', ['t2']),
    ]); // duplicated
    bad([
      r('a', ['t1', 't2', 't3']),
    ]); // unknown
    bad([
      r('a', ['t1', 't2']),
      r('b', []),
    ]); // empty realm
    bad([
      r('a', ['t1']),
      r('a', ['t2']),
    ]); // repeated realm id
  });

  test('progress in any track of any realm keeps that realm unlocked', () {
    for (final realm in catalog.realms) {
      for (final t in realm.trackIds) {
        expect(
          catalog.isUnlocked(realm, {'${t}_0': 1}),
          isTrue,
          reason: '${realm.id} locked despite progress in $t',
        );
      }
    }
  });
}
