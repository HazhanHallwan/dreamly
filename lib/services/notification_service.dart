import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;
final FlutterLocalNotificationsPlugin plugin =
    FlutterLocalNotificationsPlugin();
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _bedtimeId = 42;

  // ── Init (call once at app start) ─────────────────────────────────────────
  static Future<void> init() async {
    // 1. Set up timezone
    tz_data.initializeTimeZones();
    try {
      final tzName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzName));
    } catch (_) {
      tz.setLocalLocation(tz.UTC); // safe fallback
    }

    // 2. Init notification plugin
    const androidSettings =
        AndroidInitializationSettings('@drawable/notification_icon');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false, // we request manually later
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );
  }

  // ── Permission request ────────────────────────────────────────────────────
 static Future<bool> requestPermissions() async {
  bool granted = false;

  if (Platform.isIOS) {
    final ios = plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    granted = await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        false;
  }

  if (Platform.isAndroid) {
    final android =
        plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    granted =
        await android?.requestNotificationsPermission() ?? false;

    await android?.requestExactAlarmsPermission();
  }

  return granted;
}

  // ── Schedule daily bedtime reminder ──────────────────────────────────────
  static Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    // Cancel old reminder first
    await _plugin.cancel(_bedtimeId);

    const androidDetails = AndroidNotificationDetails(
      'bedtime_channel_v1',
      'Bedtime Reminders',
      channelDescription: 'Daily notification at your set bedtime',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@drawable/notification_icon',
      color: Color(0xFF0D1232),
      enableVibration: true,
      playSound: true,
      styleInformation: BigTextStyleInformation(
        "Time to wind down! 💤\nPut your phone away, dim the lights, and prepare for a great night's sleep.",
        contentTitle: '🌙 Bedtime Reminder',
        summaryText: 'Sleep Quality Analyzer',
      ),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _plugin.zonedSchedule(
      _bedtimeId,
      '🌙 Bedtime Reminder',
      "Time to wind down! Put your phone away and prepare for sleep. 💤",
      _nextInstanceOf(hour, minute),
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // 🔁 repeats every day
    );
  }

  // ── Cancel ────────────────────────────────────────────────────────────────
  static Future<void> cancelReminder() async {
    await _plugin.cancel(_bedtimeId);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  static tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    // If the time has already passed today, schedule for tomorrow
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  // ── Debug helper: fire test notification in 5 seconds ────────────────────
  static Future<void> sendTestNotification() async {
    await _plugin.zonedSchedule(
      99,
      '🌙 Test Notification',
      'Your bedtime reminders are working correctly! 🎉',
      tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5)),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'bedtime_channel_v1',
          'Bedtime Reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/notification_icon',
          color: Color(0xFF0D1232),
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}