import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:elnino_prep/models/heat_emergency_alert.dart';
import 'package:elnino_prep/services/heat_emergency_alert_service.dart';
import 'package:elnino_prep/services/heat_index_service.dart';
import 'package:elnino_prep/services/weather_service.dart';
import 'package:elnino_prep/widgets/emergency_alert_dialog.dart';

void main() {
  for (final width in [320.0, 360.0, 600.0]) {
    testWidgets('emergency dialog fits at ${width.toInt()}px', (tester) async {
      tester.view.physicalSize = Size(width, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmergencyAlertDialog(
              alert: HeatEmergencyAlert(
                id: 'test-alert',
                eventId: 'test-alert',
                category: HeatIndexCategory.danger,
                heatIndexC: 44.2,
                createdAt: DateTime(2026, 12, 21),
                acknowledged: false,
              ),
              onAcknowledge: () async {},
            ),
          ),
        ),
      );

      expect(find.text('HEAT ALERT – EMERGENCY ADVISORY'), findsOneWidget);
      expect(find.text('44.2°C'), findsOneWidget);
      expect(find.text('VIEW SAFETY INSTRUCTIONS'), findsOneWidget);
      expect(find.text('I UNDERSTAND'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('alert is centered over the currently active route', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: heatAlertNavigatorKey,
        home: const Scaffold(body: Center(child: Text('Home page'))),
        routes: {
          '/weather': (_) =>
              const Scaffold(body: Center(child: Text('Weather detail page'))),
        },
      ),
    );
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    heatAlertNavigatorKey.currentState!.pushNamed('/weather');
    await tester.pumpAndSettle();

    await HeatEmergencyAlertService.instance.showTestAlert(
      WeatherData(35, 60, 44, const [], DateTime(2026, 12, 21)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Weather detail page'), findsOneWidget);
    final dialogRect = tester.getRect(find.byType(Dialog));
    expect(dialogRect.center.dx, closeTo(200, 8));
    expect(dialogRect.center.dy, closeTo(400, 8));
    expect(
      find.text('TEST ALERT · NOT A LIVE WEATHER WARNING'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
