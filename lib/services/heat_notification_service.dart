import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';

import 'app_preferences.dart';
import 'heat_emergency_alert_service.dart';
import 'heat_index_service.dart';
import 'weather_service.dart';

class HeatNotificationService {
  static final plugin = FlutterLocalNotificationsPlugin();

  static Future<void> initialize({
    DidReceiveNotificationResponseCallback? onNotificationResponse,
  }) async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await plugin.initialize(
      settings: const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: onNotificationResponse,
    );

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      await plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              'heat_warnings',
              'Heat Warnings',
              description: 'Heat index safety warnings',
              importance: Importance.high,
            ),
          );
      await plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              'heat_test_alerts',
              'Heat Alert Test Notifications',
              description: 'Test alerts generated from Simulation Testing',
              importance: Importance.high,
              playSound: true,
              enableVibration: true,
            ),
          );
    }
  }

  static Future<bool> requestPermission() async {
    if (kIsWeb) return false;

    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted = await android?.requestNotificationsPermission();
    if (granted != null) return granted;

    final ios = plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final iosGranted = await ios?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
    return iosGranted ?? false;
  }

  static Future<bool> permissionGranted() async {
    if (kIsWeb) return false;

    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted = await android?.areNotificationsEnabled();
    if (granted != null) return granted;

    final ios = plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final iosGranted = await ios?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
    return iosGranted ?? false;
  }

  static Future<void> checkAndNotify({
    bool fromBackgroundTask = false,
    WeatherData? weather,
  }) async {
    final preferences = AppPreferences.instance;
    if (!preferences.heatWarningsEnabled) return;

    final reading = weather ?? await _fetchLastKnownWeather();
    if (reading == null ||
        DateTime.now().difference(reading.updatedAt).inHours >= 2) {
      return;
    }

    final category = HeatIndexService.classify(reading.heatIndexC);
    final emergency = await HeatEmergencyAlertService.instance.evaluate(
      reading,
      showPopup: !fromBackgroundTask,
    );
    if (!await permissionGranted()) return;
    final categoryName = HeatIndexService.name(category);
    final previous = preferences.lastHeatCategory;
    final rank = {
      'Not Hazardous': 0,
      'Caution': 1,
      'Extreme Caution': 2,
      'Danger': 3,
      'Extreme Danger': 4,
    };

    if (!preferences.categoryEnabled(category) ||
        category == HeatIndexCategory.notHazardous) {
      await preferences.setLastHeatCategory(categoryName);
      return;
    }

    if (fromBackgroundTask &&
        emergency != null &&
        await HeatEmergencyAlertService.instance.appIsForeground) {
      return;
    }

    final currentRank = rank[categoryName] ?? 0;
    final previousRank = rank[previous ?? 'Not Hazardous'] ?? 0;
    if (previous == categoryName ||
        currentRank <= previousRank && previousRank != 0) {
      return;
    }

    final copy = _notificationCopy(category);
    final time =
        '${reading.updatedAt.hour.toString().padLeft(2, '0')}:${reading.updatedAt.minute.toString().padLeft(2, '0')}';
    await plugin.show(
      id: category.index,
      title: copy.$1,
      body:
          '${copy.$2}\n${reading.heatIndexC.toStringAsFixed(1)}°C • ${reading.locationLabel}\nUpdated $time',
      payload: emergency == null
          ? null
          : jsonEncode({
              'type': 'heat_emergency',
              'alertId': emergency.id,
              'heatIndexC': emergency.heatIndexC,
              'createdAt': emergency.createdAt.toIso8601String(),
            }),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'heat_warnings',
          'Heat Warnings',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
    await preferences.setLastHeatCategory(categoryName);
  }

  /// Shows a clearly marked test notification for a simulated reading.
  ///
  /// This path never touches real alert history or notification preferences.
  /// Returns true if a notification was shown.
  static Future<bool> showSimulatedNotification(WeatherData weather) async {
    if (kIsWeb) return false;

    final category = HeatIndexService.classify(weather.heatIndexC);

    final granted = await permissionGranted() || await requestPermission();
    if (!granted) return false;

    final copy = _notificationCopy(category);
    await plugin.show(
      id: 1000 + category.index,
      title: '[TEST ALERT] ${copy.$1}',
      body:
          '${copy.$2}\n${weather.heatIndexC.toStringAsFixed(1)}°C • TEST conditions\nTest alert only – not a live weather warning.',
      payload: jsonEncode({
        'type': 'heat_emergency_test',
        'category': category.name,
        'heatIndexC': weather.heatIndexC,
        'createdAt': weather.updatedAt.toIso8601String(),
      }),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'heat_test_alerts',
          'Heat Alert Test Notifications',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
        iOS: DarwinNotificationDetails(presentSound: true),
      ),
    );
    return true;
  }

  static Future<WeatherData?> _fetchLastKnownWeather() async {
    final position = await Geolocator.getLastKnownPosition();
    if (position == null) return null;

    return WeatherService.fetch(position.latitude, position.longitude);
  }

  static (String, String) _notificationCopy(HeatIndexCategory category) {
    switch (category) {
      case HeatIndexCategory.caution:
        return (
          'Heat Advisory – Caution',
          'Prolonged exposure to heat may cause fatigue. Take breaks and stay hydrated.',
        );
      case HeatIndexCategory.extremeCaution:
        return (
          'Heat Warning – Extreme Caution',
          'Heat cramps and heat exhaustion are possible. Limit prolonged outdoor activities and drink plenty of water.',
        );
      case HeatIndexCategory.danger:
        return (
          'DANGER – Extreme Heat Warning!',
          'Heat cramps and heat exhaustion are likely, and continued exposure may cause heat stroke. Avoid prolonged outdoor exposure and stay in a cool or shaded area.',
        );
      case HeatIndexCategory.extremeDanger:
        return (
          'EXTREME DANGER – Critical Heat Warning!',
          'Heat stroke is imminent under these conditions. Avoid outdoor exposure and move to a cool, safe environment.',
        );
      case HeatIndexCategory.notHazardous:
        return ('Heat Index Status', 'No heat warning applies.');
    }
  }
}
