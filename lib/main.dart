import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'services/app_preferences.dart';
import 'services/heat_notification_service.dart';
import 'services/heat_emergency_alert_service.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/news_screen.dart';
import 'screens/hotlines_screen.dart';
import 'screens/alerts_screen.dart';
import 'screens/settings_screen.dart';
import 'widgets/main_navigation.dart';
import 'theme/app_theme.dart';

import 'package:workmanager/workmanager.dart';

@pragma('vm:entry-point')
void heatBackgroundCallback() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    await AppPreferences.instance.initialize();
    await HeatEmergencyAlertService.instance.initialize();
    await HeatNotificationService.initialize();
    await HeatNotificationService.checkAndNotify(fromBackgroundTask: true);
    return true;
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppPreferences.instance.initialize();
  await HeatEmergencyAlertService.instance.initialize();
  await HeatNotificationService.initialize(
    onNotificationResponse: (response) {
      HeatEmergencyAlertService.instance.handleNotificationPayload(
        response.payload,
      );
    },
  );
  final launchDetails = await HeatNotificationService.plugin
      .getNotificationAppLaunchDetails();
  if (launchDetails?.didNotificationLaunchApp ?? false) {
    HeatEmergencyAlertService.instance.handleNotificationPayload(
      launchDetails?.notificationResponse?.payload,
    );
  }

  // Do not make the first frame wait for WorkManager registration.
  runApp(const ElNinoApp());
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    unawaited(_registerBackgroundMonitoring());
  }
}

Future<void> _registerBackgroundMonitoring() async {
  try {
    await Workmanager().initialize(heatBackgroundCallback);
    await Workmanager().registerPeriodicTask(
      'heat-index-check',
      'heat-index-check',
      frequency: const Duration(minutes: 15),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  } catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'heat alert background monitoring',
        context: ErrorDescription(
          'while registering periodic background checks',
        ),
      ),
    );
  }
}

class ElNinoApp extends StatefulWidget {
  const ElNinoApp({super.key});

  @override
  State<ElNinoApp> createState() => _ElNinoAppState();
}

class _ElNinoAppState extends State<ElNinoApp> with WidgetsBindingObserver {
  Timer? _heatCheckTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(HeatEmergencyAlertService.instance.setAppForeground(true));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      HeatEmergencyAlertService.instance.onAppReady();
    });
    _heatCheckTimer = Timer.periodic(const Duration(minutes: 15), (_) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        unawaited(_checkCurrentHeatConditions());
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    unawaited(
      HeatEmergencyAlertService.instance.setAppForeground(
        state == AppLifecycleState.resumed,
      ),
    );
    if (state == AppLifecycleState.resumed) {
      HeatEmergencyAlertService.instance.onAppReady();
      unawaited(_checkCurrentHeatConditions());
    }
  }

  Future<void> _checkCurrentHeatConditions() async {
    try {
      final weather = await HeatEmergencyAlertService.instance
          .checkCurrentConditions();
      if (weather != null) {
        await HeatNotificationService.checkAndNotify(weather: weather);
      }
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'heat alert monitoring',
          context: ErrorDescription(
            'while checking current heat conditions in the foreground',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _heatCheckTimer?.cancel();
    unawaited(HeatEmergencyAlertService.instance.setAppForeground(false));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preferences = AppPreferences.instance;
    return AnimatedBuilder(
      animation: preferences,
      builder: (context, _) => MaterialApp(
        navigatorKey: heatAlertNavigatorKey,
        title: 'Heat Alert',
        debugShowCheckedModeBanner: false,
        routes: {
          MainTab.home.route: (_) => const HomeScreen(),
          MainTab.updates.route: (_) => const NewsScreen(),
          MainTab.emergency.route: (_) => const HotlinesScreen(),
          MainTab.alerts.route: (_) => const AlertsScreen(),
          MainTab.settings.route: (_) => const SettingsScreen(),
        },
        locale: Locale(preferences.language == 'Filipino' ? 'fil' : 'en'),
        themeMode: switch (preferences.themeMode) {
          AppThemeMode.system => ThemeMode.system,
          AppThemeMode.light => ThemeMode.light,
          AppThemeMode.dark => ThemeMode.dark,
        },
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: const SplashScreen(),
      ),
    );
  }
}
