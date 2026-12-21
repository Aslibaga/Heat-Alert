// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:elnino_prep/main.dart';
import 'package:elnino_prep/screens/crops_screen.dart';
import 'package:elnino_prep/screens/home_screen.dart';
import 'package:elnino_prep/services/app_preferences.dart';
import 'package:elnino_prep/widgets/main_navigation.dart';

Future<void> _dismissLocationPrompt(WidgetTester tester) async {
  final notNow = find.text('Not now');
  if (notNow.evaluate().isNotEmpty) {
    await tester.tap(notNow);
    await tester.pump(const Duration(milliseconds: 350));
  }
}

void main() {
  testWidgets('App shows its splash screen before opening home', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ElNinoApp());
    await tester.pump();

    expect(find.text('Heat Alert'), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Heat Alert'), findsOneWidget);
    expect(find.text('Profile'), findsNothing);
    expect(find.text('Log Out'), findsNothing);
  });

  testWidgets('Dark mode styles home text and panels for contrast', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await AppPreferences.instance.initialize();
    await AppPreferences.instance.setHeatNotificationDecision(false);
    await tester.pumpWidget(const ElNinoApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    await _dismissLocationPrompt(tester);

    await AppPreferences.instance.setDarkMode(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    final darkTheme = app.darkTheme!;
    expect(app.theme?.brightness, Brightness.light);
    expect(darkTheme.colorScheme.onSurface, const Color(0xFFFFFFFF));
    expect(darkTheme.colorScheme.onSurfaceVariant, const Color(0xFFE0E0E0));

    final home = find.byType(HomeScreen);
    expect(home, findsOneWidget);
    expect(
      Theme.of(tester.element(home)).scaffoldBackgroundColor,
      darkTheme.scaffoldBackgroundColor,
    );
    final scaffold = tester.widget<Scaffold>(
      find.descendant(of: home, matching: find.byType(Scaffold)),
    );
    // The warm gradient is painted behind the Scaffold by GlassBackground.
    expect(scaffold.backgroundColor, Colors.transparent);

    await tester.scrollUntilVisible(
      find.text('Explore'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final explore = tester.widget<Text>(find.text('Explore'));
    expect(explore.style?.color, darkTheme.colorScheme.onSurfaceVariant);

    await tester.scrollUntilVisible(
      find.text('Rain & Dry Days'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    final featureCard = find
        .ancestor(
          of: find.text('Rain & Dry Days'),
          matching: find.byType(Material),
        )
        .first;
    final panel = tester.widget<Material>(featureCard);
    expect(panel.color, darkTheme.cardTheme.color);
  });

  testWidgets('bottom navigation opens each destination and selects it', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await AppPreferences.instance.initialize();
    await AppPreferences.instance.setHeatNotificationDecision(false);
    await tester.pumpWidget(const ElNinoApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    await _dismissLocationPrompt(tester);

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Settings'), findsOneWidget);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    final navigation = find.byWidget(scaffold.bottomNavigationBar!);
    final itemCenters = [
      tester
          .getCenter(
            find.descendant(
              of: navigation,
              matching: find.byIcon(Icons.home_rounded),
            ),
          )
          .dx,
      tester
          .getCenter(
            find.descendant(
              of: navigation,
              matching: find.byIcon(Icons.play_circle_fill_rounded),
            ),
          )
          .dx,
      tester
          .getCenter(
            find.descendant(
              of: navigation,
              matching: find.byIcon(Icons.phone_in_talk_rounded),
            ),
          )
          .dx,
      tester
          .getCenter(
            find.descendant(
              of: navigation,
              matching: find.byIcon(Icons.notifications_active_outlined),
            ),
          )
          .dx,
      tester
          .getCenter(
            find.descendant(
              of: navigation,
              matching: find.byIcon(Icons.settings_outlined),
            ),
          )
          .dx,
    ];
    final gaps = List.generate(
      itemCenters.length - 1,
      (index) => itemCenters[index + 1] - itemCenters[index],
    );
    for (final gap in gaps.skip(1)) {
      expect(gap, closeTo(gaps.first, 2));
    }

    Future<void> tapDestination(
      String label,
      String pageTitle,
      MainTab tab,
    ) async {
      final item = find
          .ancestor(of: find.text(label).last, matching: find.byType(InkWell))
          .first;
      await tester.tap(item);
      for (var frame = 0; frame < 5; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
      expect(find.text(pageTitle, skipOffstage: false), findsWidgets);
      final selectedTabs = find
          .byType(MainNavigationBar, skipOffstage: false)
          .evaluate()
          .map((element) => (element.widget as MainNavigationBar).currentTab);
      expect(selectedTabs, contains(tab));
      expect(find.text(pageTitle), findsWidgets);
    }

    await tapDestination('Updates', 'News & Videos', MainTab.updates);
    await tapDestination('Emergency', 'Emergency Hotlines', MainTab.emergency);
    await tapDestination('Alerts', 'Alerts', MainTab.alerts);
    await tapDestination('Settings', 'Settings', MainTab.settings);
    await tapDestination('Home', 'Heat Alert', MainTab.home);
  });

  testWidgets('Quick Guides expand, scroll, and open a guide', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await AppPreferences.instance.initialize();
    await AppPreferences.instance.setHeatNotificationDecision(false);
    await tester.pumpWidget(const ElNinoApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    await _dismissLocationPrompt(tester);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.tap(find.byTooltip('Open navigation menu'));
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    final drawerScroller = find
        .descendant(of: find.byType(Drawer), matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(
      find.text('LEARN AND PREPARE'),
      200,
      scrollable: drawerScroller,
    );
    expect(find.text('LEARN AND PREPARE'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Quick Guides'),
      100,
      scrollable: drawerScroller,
    );
    await tester.ensureVisible(find.text('Quick Guides'));
    await tester.pump();
    await tester.tap(find.text('Quick Guides'));
    for (var frame = 0; frame < 4; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.scrollUntilVisible(
      find.text('Conserve Water'),
      150,
      scrollable: drawerScroller,
    );
    expect(find.text('Conserve Water'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('How to Plant'),
      200,
      scrollable: drawerScroller,
    );
    await tester.ensureVisible(find.text('How to Plant').last);
    await tester.pump();
    await tester.tap(find.text('How to Plant').last);
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(CropsScreen), findsOneWidget);
    expect(find.text('Planting in the dry season'), findsOneWidget);
  });

  testWidgets('bottom navigation resolves its named route', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          MainTab.updates.route: (_) =>
              const Scaffold(body: Text('Updates route reached')),
        },
        home: const Scaffold(
          bottomNavigationBar: MainNavigationBar(currentTab: MainTab.home),
        ),
      ),
    );

    await tester.tap(find.text('Updates'));
    await tester.pumpAndSettle();
    expect(find.text('Updates route reached'), findsOneWidget);
  });
}
