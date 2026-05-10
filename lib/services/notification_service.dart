import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../utils/constants.dart';

/// Service for managing local notifications.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// Initialize the notification plugin.
  Future<void> initialize() async {
    if (_isInitialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channel
    const channel = AndroidNotificationChannel(
      AppConstants.notifChannelId,
      AppConstants.notifChannelName,
      description: AppConstants.notifChannelDesc,
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(channel);

    _isInitialized = true;
  }

  /// Request notification permission (Android 13+).
  Future<bool> requestPermission() async {
    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    final granted = await androidPlugin?.requestNotificationsPermission();
    return granted ?? false;
  }

  /// Show a notification.
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      AppConstants.notifChannelId,
      AppConstants.notifChannelName,
      channelDescription: AppConstants.notifChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      showWhen: true,
      styleInformation: BigTextStyleInformation(''),
    );

    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(id, title, body, details);
  }

  /// Show a grouped summary notification for multiple items.
  Future<void> showExpiryAlerts({
    required List<String> expiredItems,
    required List<String> warningItems,
  }) async {
    int notifId = 1000;

    // Show individual expired alerts
    for (final name in expiredItems) {
      await showNotification(
        id: notifId++,
        title: '❌ Barang Sudah Expired!',
        body: '$name sudah melewati tanggal expired.',
      );
    }

    // Show individual warning alerts
    for (final name in warningItems) {
      await showNotification(
        id: notifId++,
        title: '⚠️ Mendekati Expired',
        body: '$name mendekati tanggal expired.',
      );
    }

    // Show summary if multiple
    final totalAlerts = expiredItems.length + warningItems.length;
    if (totalAlerts > 1) {
      await showNotification(
        id: 999,
        title: '📦 ExReport - Ringkasan',
        body:
            '${expiredItems.length} expired, ${warningItems.length} mendekati expired.',
      );
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Could navigate to specific item — for now, just open app
    debugPrint('Notification tapped: ${response.payload}');
  }
}
