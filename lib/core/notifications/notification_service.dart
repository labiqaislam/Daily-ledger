// lib/core/notifications/notification_service.dart
// Used only in the FOREGROUND (main isolate).

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'news_updates';
  static const String _channelName = 'News Updates';
  static const String _channelDesc = 'Notifications for new news articles';

  bool _initialized = false;

  // ── Init (call once from main()) ──────────────────────────────────────────

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: _onTapped,
    );

    // Create the Android channel so background notifications land correctly
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: _channelDesc,
            importance: Importance.high,
            enableVibration: true,
            playSound: true,
          ),
        );

    _initialized = true;
  }

  // ── Permission ────────────────────────────────────────────────────────────

  Future<bool> requestPermission() async {
    final android =
        _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
    final androidOk = await android?.requestNotificationsPermission();

    final ios =
        _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
    final iosOk = await ios?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );

    // null means Android < 13 — permission implicit, treat as granted
    return (androidOk ?? true) || (iosOk ?? true);
  }

  Future<bool> areNotificationsEnabled() async {
    final android =
        _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
    return await android?.areNotificationsEnabled() ?? true;
  }

  // ── Cancel ────────────────────────────────────────────────────────────────

  Future<void> cancelAll() async => _plugin.cancelAll();
  Future<void> cancel(int id) async => _plugin.cancel(id);

  // ── Tap handler ───────────────────────────────────────────────────────────
  void _onTapped(NotificationResponse response) {
    // App opens to home naturally.
  }
}
