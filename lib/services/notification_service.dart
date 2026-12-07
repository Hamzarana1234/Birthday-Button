import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/birthday_model.dart';
import '../utils/date_utils.dart' as birthday_dates;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  void Function(String?)? _onNotificationTap;
  bool _initialized = false;

  Future<void> initialize(void Function(String?) onNotificationTap) async {
    _onNotificationTap = onNotificationTap;
    if (_initialized) return;
    tz_data.initializeTimeZones();
    final timezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezone.identifier));
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        _onNotificationTap?.call(response.payload);
      },
    );
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.requestNotificationsPermission();
    _initialized = true;
    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    final payload = launchDetails?.notificationResponse?.payload;
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      _onNotificationTap?.call(payload);
    }
  }

  Future<void> rescheduleAll(List<Birthday> birthdays) async {
    _ensureInitialized();
    await _plugin.cancelAll();
    for (final birthday in birthdays) {
      await schedule(birthday);
    }
  }

  Future<void> schedule(Birthday birthday) async {
    _ensureInitialized();
    final id = birthday.id;
    if (id == null) return;
    final pieces = birthday.reminderTime.split(':');
    final hour = int.tryParse(pieces.first) ?? 9;
    final minute = pieces.length > 1 ? int.tryParse(pieces[1]) ?? 0 : 0;
    final now = tz.TZDateTime.now(tz.local);
    final nextDate = birthday_dates.nextBirthday(
      birthday.dateOfBirth,
      from: now,
    );
    var scheduled = tz.TZDateTime(
      tz.local,
      nextDate.year,
      nextDate.month,
      nextDate.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      var year = nextDate.year + 1;
      var day = birthday.dateOfBirth.day;
      if (birthday.dateOfBirth.month == DateTime.february &&
          day == 29 &&
          !_isLeapYear(year)) {
        day = 28;
      }
      scheduled = tz.TZDateTime(
        tz.local,
        year,
        birthday.dateOfBirth.month,
        day,
        hour,
        minute,
      );
    }
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'birthday_reminders',
        'Birthday reminders',
        channelDescription: 'Yearly reminders for birthdays you save.',
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
      ),
    );
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: '🎂 ${birthday.name}\'s Birthday Today!',
        body: 'Tap to send a birthday card.',
        scheduledDate: scheduled,
        notificationDetails: details,
        payload: id.toString(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );
    } on PlatformException catch (error) {
      if (error.code != 'exact_alarms_not_permitted') rethrow;
      debugPrint(
        'Exact alarm access unavailable; using inexact reminder: $error',
      );
      await _plugin.zonedSchedule(
        id: id,
        title: '🎂 ${birthday.name}\'s Birthday Today!',
        body: 'Tap to send a birthday card.',
        scheduledDate: scheduled,
        notificationDetails: details,
        payload: id.toString(),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );
    }
  }

  Future<void> cancel(int id) async {
    _ensureInitialized();
    await _plugin.cancel(id: id);
  }

  Future<bool> canScheduleExactAlarms() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.canScheduleExactNotifications() ?? true;
  }

  Future<bool> requestExactAlarmPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestExactAlarmsPermission() ?? true;
  }

  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError('Notification service has not been initialized.');
    }
  }

  bool _isLeapYear(int year) =>
      year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);
}
