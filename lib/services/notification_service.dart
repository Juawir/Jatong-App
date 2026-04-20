import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._init();
  NotificationService._init();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Initialize the notification service
  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
  }

  /// Request notification permission
  Future<bool> requestPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }

  /// Schedule alarm
  Future<void> scheduleAgendaAlarm({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String sound = 'default',
  }) async {
    if (scheduledDate.isBefore(DateTime.now())) {
      debugPrint('Skipped past schedule: $scheduledDate');
      return;
    }

    final tzScheduledDate = tz.TZDateTime.from(scheduledDate, tz.local);

    // Map sound key to channel & sound resource
    final channelId = 'agenda_alarm_$sound';
    final channelName = _getSoundChannelName(sound);
    final soundRes = sound == 'default'
        ? null
        : RawResourceAndroidNotificationSound(sound);

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: 'Notifikasi alarm agenda - $channelName',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      sound: soundRes,
      enableVibration: true,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      styleInformation: BigTextStyleInformation(body),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.zonedSchedule(
      id,
      '🔔 $title',
      body,
      tzScheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'agenda_$id',
    );

    debugPrint('Alarm scheduled: "$title" at $scheduledDate (id=$id, sound=$sound)');
  }

  /// Get human-readable channel name for sound
  String _getSoundChannelName(String sound) {
    switch (sound) {
      case 'alarm_gentle':
        return 'Alarm Lembut';
      case 'alarm_classic':
        return 'Alarm Klasik';
      case 'alarm_urgent':
        return 'Alarm Mendesak';
      case 'alarm_chime':
        return 'Alarm Bel';
      default:
        return 'Alarm Default';
    }
  }

  /// Cancel specific alarm
  Future<void> cancelAlarm(int id) async {
    await _plugin.cancel(id);
  }

  /// Cancel all alarms
  Future<void> cancelAllAlarms() async {
    await _plugin.cancelAll();
  }

  /// Test notification
  Future<void> showTestNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Test Notifications',
      channelDescription: 'Testing channel',
      importance: Importance.high,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      0,
      '✅ Notifikasi Aktif!',
      'Alarm agenda berjalan dengan baik.',
      details,
    );
  }

  /// Debug pending notifications
  Future<List<PendingNotificationRequest>> getPendingAlarms() async {
    return await _plugin.pendingNotificationRequests();
  }
}
