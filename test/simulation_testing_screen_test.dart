import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:elnino_prep/screens/simulation_testing_screen.dart';
import 'package:elnino_prep/screens/weather_screen.dart';
import 'package:elnino_prep/services/simulation_mode_service.dart';

void main() {
  setUp(SimulationModeService.instance.useLiveMode);
  tearDown(SimulationModeService.instance.useLiveMode);

  testWidgets('dedicated page clearly labels test-only controls', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SimulationTestingScreen()));

    expect(find.text('Simulation Testing'), findsOneWidget);
    expect(find.textContaining('TESTING ONLY'), findsOneWidget);
    expect(find.text('Set Test Readings'), findsOneWidget);
    expect(find.text('TEST SEVERITY LEVELS'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Test Android Notification'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Test Android Notification'), findsOneWidget);
    expect(find.text('Test Emergency Popup'), findsOneWidget);
    expect(find.text('Test Both'), findsOneWidget);
    expect(
      find.text('Set test readings or choose a severity profile to begin.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('severity profile selection calculates a test reading', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SimulationTestingScreen()));
    await tester.tap(find.widgetWithText(ActionChip, 'Danger'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Test Android Notification'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Danger · Air'), findsOneWidget);
    expect(find.text('Test Android Notification'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Weather screen remains live when a test profile is active', (
    tester,
  ) async {
    SimulationModeService.instance.applySimulation(
      temperatureC: 40,
      humidity: 70,
    );

    await tester.pumpWidget(const MaterialApp(home: WeatherScreen()));
    await tester.pump();

    expect(find.text('Live Weather'), findsOneWidget);
    expect(find.textContaining('SIMULATED DATA'), findsNothing);
    expect(find.text('40.0°C'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
