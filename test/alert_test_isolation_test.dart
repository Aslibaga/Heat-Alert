import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:elnino_prep/services/app_preferences.dart';
import 'package:elnino_prep/services/heat_emergency_alert_service.dart';
import 'package:elnino_prep/services/weather_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a test popup cannot replace a real popup or enter history', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await AppPreferences.instance.initialize();
    final service = HeatEmergencyAlertService.instance;
    await service.initialize();

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: heatAlertNavigatorKey,
        home: const Scaffold(body: Center(child: Text('Monitoring'))),
      ),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    final realAlert = await service.evaluate(
      WeatherData(38, 60, 44, const [], DateTime(2026, 12, 21)),
    );
    await tester.pumpAndSettle();
    expect(realAlert, isNotNull);
    expect(find.text('44.0°C'), findsOneWidget);
    expect(service.history, hasLength(1));
    expect(service.hasVisibleRealEmergencyAlert, isTrue);

    final testAlert = await service.showTestAlert(
      WeatherData(40, 70, 54, const [], DateTime(2026, 12, 21)),
    );
    await tester.pumpAndSettle();

    expect(testAlert, isNull);
    expect(find.text('44.0°C'), findsOneWidget);
    expect(find.text('TEST ALERT · NOT A LIVE WEATHER WARNING'), findsNothing);
    expect(service.history, hasLength(1));

    await tester.ensureVisible(find.text('I UNDERSTAND'));
    await tester.pump();
    await tester.tap(find.text('I UNDERSTAND'));
    await tester.pumpAndSettle();
    expect(service.history.single.acknowledged, isTrue);
    expect(service.hasVisibleRealEmergencyAlert, isFalse);

    final acknowledgedTest = await service.showTestAlert(
      WeatherData(40, 70, 54, const [], DateTime(2026, 12, 21)),
    );
    await tester.pumpAndSettle();
    expect(acknowledgedTest, isNotNull);
    expect(
      find.text('TEST ALERT · NOT A LIVE WEATHER WARNING'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('I UNDERSTAND'));
    await tester.pump();
    await tester.tap(find.text('I UNDERSTAND'));
    await tester.pumpAndSettle();
    expect(service.history, hasLength(1));
    expect(service.history.single.acknowledged, isTrue);
  });
}
