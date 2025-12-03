import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hourlychime_flutter/core/utils/chime_helpers.dart';
import 'package:timezone/timezone.dart' as tz;

const String _channelId = 'daily_chime_notification_channel';
const String _channelName = 'Daily Chime Notification Channel';

class NotificationService {
  NotificationService(this._flutterLocalNotificationsPlugin);

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;

  // *: For Android
  AndroidNotificationDetails _androidDetails(int toneId) =>
      AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'Notifications for hourly or daily chimes',
      );

  // *: For iOS
  DarwinNotificationDetails _iosDetails(int chimeToneId, {TimeOfDay? time}) =>
      DarwinNotificationDetails(
        presentSound: true,
        presentAlert: true,
        sound: getChimeToneFileName(chimeToneId, time: time),
      );

  Future<void> scheduleDailyNotification(
    TimeOfDay time, {
    int chimeToneId = 0,
  }) async {
    final notificationId = time.asNotificationId();
    final scheduledDate = _nextInstanceOf(time);

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      notificationId,
      "It's ${time.formatTimeOfDay()}.",
      null,
      scheduledDate,
      NotificationDetails(
        android: _androidDetails(chimeToneId),
        iOS: _iosDetails(chimeToneId, time: time),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  tz.TZDateTime _nextInstanceOf(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  // *: For canceling a specific notification
  Future<void> cancelNotification(TimeOfDay time) async =>
      await _flutterLocalNotificationsPlugin.cancel(time.asNotificationId());

  // *: For canceling all notifications
  Future<void> cancelAllNotifications() async =>
      await _flutterLocalNotificationsPlugin.cancelAll();
}
