import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:elnino_prep/screens/simulation_testing_screen.dart';
import 'package:elnino_prep/services/app_preferences.dart';
import 'package:elnino_prep/services/heat_emergency_alert_service.dart';
import 'package:elnino_prep/services/heat_index_service.dart';
import 'package:elnino_prep/services/heat_notification_service.dart';
import 'package:elnino_prep/services/simulation_mode_service.dart';
import 'package:elnino_prep/services/weather_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'test actions are separate and real alerts notify, deduplicate, and escalate',
    (tester) async {
      const channel = MethodChannel(
        'dexterous.com/flutter/local_notifications',
      );
      final calls = <MethodCall>[];
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      AndroidFlutterLocalNotificationsPlugin.registerWith();
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
        SimulationModeService.instance.useLiveMode();
      });

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            switch (call.method) {
              case 'areNotificationsEnabled':
              case 'requestNotificationsPermission':
                return true;
              case 'initialize':
                return true;
              default:
                return null;
            }
          });
      SharedPreferences.setMockInitialValues({});
      await AppPreferences.instance.initialize();
      await AppPreferences.instance.setHeatNotificationDecision(false);
      await HeatNotificationService.initialize();
      final alertService = HeatEmergencyAlertService.instance;
      await alertService.initialize();
      await alertService.setAppForeground(true);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      SimulationModeService.instance.applySimulation(
        temperatureC: 40,
        humidity: 70,
      );
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: heatAlertNavigatorKey,
          home: const SimulationTestingScreen(),
        ),
      );
      await tester.pumpAndSettle();

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Test Emergency Popup'),
        180,
        scrollable: scrollable,
      );
      await tester.tap(find.text('Test Emergency Popup'));
      await tester.pumpAndSettle();
      expect(
        find.text('TEST ALERT · NOT A LIVE WEATHER WARNING'),
        findsOneWidget,
      );
      expect(_showCalls(calls), isEmpty);
      await tester.ensureVisible(find.text('I UNDERSTAND'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('I UNDERSTAND'));
      await tester.pumpAndSettle();
      expect(alertService.history, isEmpty);

      await tester.tap(find.text('Test Android Notification'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(_showCalls(calls), hasLength(1));
      expect(
        (_showCalls(calls).single.arguments as Map)['title'] as String,
        startsWith('[TEST ALERT]'),
      );

      await tester.ensureVisible(find.text('Test Both'));
      await tester.tap(find.text('Test Both'));
      await tester.pumpAndSettle();
      expect(
        find.text('TEST ALERT · NOT A LIVE WEATHER WARNING'),
        findsOneWidget,
      );
      expect(_showCalls(calls), hasLength(2));
      await tester.ensureVisible(find.text('I UNDERSTAND'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('I UNDERSTAND'));
      await tester.pumpAndSettle();
      expect(alertService.history, isEmpty);

      calls.clear();
      final danger = WeatherData(
        39,
        65,
        44,
        const [],
        DateTime.now(),
        'Live location',
      );
      await HeatNotificationService.checkAndNotify(weather: danger);
      await tester.pumpAndSettle();
      expect(find.text('44.0°C'), findsOneWidget);
      expect(alertService.hasVisibleRealEmergencyAlert, isTrue);
      expect(alertService.history, hasLength(1));
      expect(alertService.history.single.isTest, isFalse);
      expect(_showCalls(calls), hasLength(1));
      expect(
        (_showCalls(calls).single.arguments as Map)['title'] as String,
        isNot(startsWith('[TEST ALERT]')),
      );

      await HeatNotificationService.checkAndNotify(weather: danger);
      await tester.pumpAndSettle();
      expect(alertService.history, hasLength(1));
      expect(_showCalls(calls), hasLength(1));

      final extreme = WeatherData(
        45,
        75,
        53,
        const [],
        DateTime.now(),
        'Live location',
      );
      await HeatNotificationService.checkAndNotify(weather: extreme);
      await tester.pumpAndSettle();
      expect(find.text('53.0°C'), findsOneWidget);
      expect(alertService.history, hasLength(2));
      expect(
        alertService.history.first.category,
        HeatIndexCategory.extremeDanger,
      );
      expect(alertService.history.last.category, HeatIndexCategory.danger);
      expect(_showCalls(calls), hasLength(2));

      await tester.ensureVisible(find.text('I UNDERSTAND'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('I UNDERSTAND'));
      await tester.pumpAndSettle();
      await HeatNotificationService.checkAndNotify(
        weather: WeatherData(20, 50, 20),
      );
      await alertService.setAppForeground(false);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);

      calls.clear();
      await HeatNotificationService.checkAndNotify(
        fromBackgroundTask: true,
        weather: danger,
      );
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(_showCalls(calls), hasLength(1));
      expect(alertService.history.last.isTest, isFalse);
      debugDefaultTargetPlatformOverride = null;
    },
  );
}

List<MethodCall> _showCalls(List<MethodCall> calls) =>
    calls.where((call) => call.method == 'show').toList();
