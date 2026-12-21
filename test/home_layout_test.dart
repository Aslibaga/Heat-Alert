import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:elnino_prep/screens/home_screen.dart';
import 'package:elnino_prep/screens/simulation_testing_screen.dart';
import 'package:elnino_prep/services/app_preferences.dart';
import 'package:elnino_prep/services/simulation_mode_service.dart';

void main() {
  for (final width in [320.0, 1000.0]) {
    testWidgets('dashboard fits at ${width.toInt()}px width', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      await AppPreferences.instance.initialize();
      await AppPreferences.instance.setHeatNotificationDecision(false);
      await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

      for (var frame = 0; frame < 5; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      final notNow = find.text('Not now');
      if (notNow.evaluate().isNotEmpty) {
        await tester.tap(notNow);
        await tester.pump(const Duration(milliseconds: 300));
      }

      expect(find.text('CURRENT HEAT INDEX'), findsOneWidget);
      expect(find.text('CALCULATED HEAT INDEX'), findsNothing);
      expect(find.text('HEAT INDEX MONITORING'), findsNothing);
      expect(find.text('Set Test Readings'), findsNothing);
      expect(find.text('SIMULATION'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Explore'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Rain & Dry Days'), findsOneWidget);
      expect(find.text('Heat First Aid'), findsOneWidget);
      expect(find.text('Help Map'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Home ignores simulated values and shows live-only states', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await AppPreferences.instance.initialize();
    await AppPreferences.instance.setHeatNotificationDecision(false);
    SimulationModeService.instance.applySimulation(
      temperatureC: 40,
      humidity: 70,
    );
    addTearDown(SimulationModeService.instance.useLiveMode);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final notNow = find.text('Not now');
    if (notNow.evaluate().isNotEmpty) {
      await tester.tap(notNow);
      await tester.pump(const Duration(milliseconds: 300));
    }

    expect(find.text('CURRENT HEAT INDEX'), findsOneWidget);
    expect(find.text('HEAT INDEX MONITORING'), findsNothing);
    expect(find.text('SIMULATION'), findsNothing);
    expect(find.text('TEST scenario'), findsNothing);
    expect(find.text('40.0°C'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('drawer opens the dedicated Simulation Testing page', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await AppPreferences.instance.initialize();
    await AppPreferences.instance.setHeatNotificationDecision(false);
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump(const Duration(milliseconds: 300));

    final notNow = find.text('Not now');
    if (notNow.evaluate().isNotEmpty) {
      await tester.tap(notNow);
      await tester.pump(const Duration(milliseconds: 300));
    }

    await tester.tap(find.byTooltip('Open navigation menu'));
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final drawerScroller = find
        .descendant(of: find.byType(Drawer), matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(
      find.text('Simulation Testing'),
      200,
      scrollable: drawerScroller,
    );
    await tester.ensureVisible(find.text('Simulation Testing'));
    await tester.pump();
    await tester.tap(find.text('Simulation Testing'));
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(SimulationTestingScreen), findsOneWidget);
    expect(find.text('Simulation Testing'), findsOneWidget);
    expect(find.textContaining('TESTING ONLY'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
