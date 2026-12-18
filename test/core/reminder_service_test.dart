import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/reminder_service.dart';
import 'package:mitoosa/features/settings/reminder_row.dart';
import 'package:mitoosa/widgets/toggle_switch.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeScheduler implements ReminderScheduler {
  FakeScheduler({this.granted = true});
  final bool granted;
  int? hour;
  bool cancelled = false;

  @override
  Future<bool> scheduleDaily(int h) async {
    if (!granted) return false;
    hour = h;
    return true;
  }

  @override
  Future<void> cancel() async => cancelled = true;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('off by default; enabling schedules and disabling cancels', () async {
    final fake = FakeScheduler();
    final s = ReminderService(await SharedPreferences.getInstance(), fake);
    expect(s.enabled, isFalse);
    expect(await s.setEnabled(true), isTrue);
    expect(fake.hour, ReminderService.reminderHour);
    expect(s.enabled, isTrue);
    await s.setEnabled(false);
    expect(fake.cancelled, isTrue);
    expect(s.enabled, isFalse);
  });

  test('refused permission leaves it off', () async {
    final s = ReminderService(
      await SharedPreferences.getInstance(),
      FakeScheduler(granted: false),
    );
    expect(await s.setEnabled(true), isFalse);
    expect(s.enabled, isFalse);
  });

  testWidgets('row explains a refused permission', (tester) async {
    final service = ReminderService(
      await SharedPreferences.getInstance(),
      FakeScheduler(granted: false),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ReminderRow(load: () async => service)),
      ),
    );
    await tester.pump();
    await tester.tap(find.byType(ToggleSwitch));
    await tester.pump();
    expect(find.textContaining('Allow notifications'), findsOneWidget);
  });
}
