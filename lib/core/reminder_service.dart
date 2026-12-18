import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Platform side of the daily reminder, faked in tests.
abstract class ReminderScheduler {
  /// Asks for permission and schedules a repeating daily notification.
  /// Returns false when permission is refused.
  Future<bool> scheduleDaily(int hour);
  Future<void> cancel();
}

/// Opt-in daily practice reminder (#91). Off by default; permission is only
/// requested when the player turns it on. Not available on the web.
class ReminderService {
  ReminderService(this._prefs, this._scheduler);

  final SharedPreferences _prefs;
  final ReminderScheduler _scheduler;

  static const reminderHour = 18;
  static const _key = 'daily_reminder_enabled';

  static bool get isSupported =>
      !kIsWeb &&
      const {
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }.contains(defaultTargetPlatform);

  static Future<ReminderService> load() async => ReminderService(
    await SharedPreferences.getInstance(),
    LocalNotificationScheduler(),
  );

  bool get enabled => _prefs.getBool(_key) ?? false;

  /// Returns the resulting state: false if permission was refused.
  Future<bool> setEnabled(bool value) async {
    var result = false;
    if (value) {
      result = await _scheduler.scheduleDaily(reminderHour);
    } else {
      await _scheduler.cancel();
    }
    await _prefs.setBool(_key, result);
    return result;
  }
}

class LocalNotificationScheduler implements ReminderScheduler {
  static const _id = 9100;
  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> _init() async {
    tzdata.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: darwin,
        macOS: darwin,
      ),
    );
  }

  Future<bool> _requestPermission() async {
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    final mac = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    if (mac != null) {
      return await mac.requestPermissions(alert: true, sound: true) ?? false;
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<bool> scheduleDaily(int hour) async {
    await _init();
    if (!await _requestPermission()) return false;
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id: _id,
      title: 'miToosa',
      body: "Today's daily challenge is waiting.",
      scheduledDate: next,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails('daily', 'Daily reminder'),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
    return true;
  }

  @override
  Future<void> cancel() async {
    await _init();
    await _plugin.cancel(id: _id);
  }
}
