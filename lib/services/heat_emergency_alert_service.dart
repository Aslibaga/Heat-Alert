import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/heat_emergency_alert.dart';
import '../widgets/emergency_alert_dialog.dart';
import 'app_preferences.dart';
import 'heat_index_service.dart';
import 'weather_service.dart';

final GlobalKey<NavigatorState> heatAlertNavigatorKey =
    GlobalKey<NavigatorState>();

class HeatEmergencyAlertService extends ChangeNotifier {
  HeatEmergencyAlertService._();

  static final instance = HeatEmergencyAlertService._();

  static const _historyKey = 'heat_emergency_alert_history';
  static const _activeEventKey = 'heat_emergency_active_event';
  static const _activeSeverityKey = 'heat_emergency_active_severity';
  static const _appForegroundKey = 'heat_alert_app_foreground';
  static const _historyLimit = 50;

  final List<HeatEmergencyAlert> _history = [];
  SharedPreferences? _preferences;
  Future<void>? _initialization;
  String? _activeEventId;
  int _activeSeverity = -1;
  String? _pendingPayload;
  HeatEmergencyAlert? _pendingAlert;
  Route<dynamic>? _dialogRoute;
  String? _visibleAlertId;
  bool _visibleAlertIsTest = false;

  List<HeatEmergencyAlert> get history => List.unmodifiable(_history.reversed);
  bool get hasVisibleRealEmergencyAlert =>
      _visibleAlertId != null && !_visibleAlertIsTest;

  Future<void> initialize() {
    return _initialization ??= _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final preferences = await SharedPreferences.getInstance();
    final savedHistory = preferences.getString(_historyKey);
    if (savedHistory != null) {
      final decoded = jsonDecode(savedHistory) as List<dynamic>;
      _history.addAll(
        decoded.map(
          (entry) => HeatEmergencyAlert.fromJson(
            Map<String, dynamic>.from(entry as Map),
          ),
        ),
      );
    }
    _activeEventId = preferences.getString(_activeEventKey);
    _activeSeverity = preferences.getInt(_activeSeverityKey) ?? -1;
    _preferences = preferences;
  }

  Future<HeatEmergencyAlert?> evaluate(
    WeatherData weather, {
    bool showPopup = true,
  }) async {
    await initialize();
    await _refreshStoredAlerts();
    final category = HeatIndexService.classify(weather.heatIndexC);
    if (category.index < HeatIndexCategory.danger.index) {
      await _clearActiveEvent();
      return null;
    }

    final preferences = AppPreferences.instance;
    if (!preferences.heatWarningsEnabled ||
        !preferences.categoryEnabled(category)) {
      return null;
    }

    HeatEmergencyAlert? currentAlert;
    if (_activeEventId != null) {
      for (final entry in _history.reversed) {
        if (entry.eventId == _activeEventId &&
            entry.category.index == _activeSeverity) {
          currentAlert = entry;
          break;
        }
      }
    }

    late final HeatEmergencyAlert alert;
    if (_activeEventId == null || currentAlert == null) {
      _activeEventId = DateTime.now().microsecondsSinceEpoch.toString();
      _activeSeverity = category.index;
      alert = _createAlert(_activeEventId!, category, weather);
      _history.add(alert);
      await _persistState();
    } else if (category.index > _activeSeverity) {
      _activeSeverity = category.index;
      alert = _createAlert(_activeEventId!, category, weather);
      _history.add(alert);
      await _persistState();
    } else {
      alert = currentAlert;
    }

    if (showPopup && !alert.acknowledged) _present(alert);
    return alert;
  }

  Future<void> setAppForeground(bool isForeground) async {
    await initialize();
    await _preferences!.setBool(_appForegroundKey, isForeground);
  }

  Future<bool> get appIsForeground async {
    await initialize();
    await _preferences!.reload();
    return _preferences!.getBool(_appForegroundKey) ?? false;
  }

  Future<HeatEmergencyAlert?> showTestAlert(WeatherData weather) async {
    final category = HeatIndexService.classify(weather.heatIndexC);
    if (category.index < HeatIndexCategory.danger.index) return null;

    final id = 'test-${DateTime.now().microsecondsSinceEpoch}';
    final alert = HeatEmergencyAlert(
      id: id,
      eventId: id,
      category: category,
      heatIndexC: weather.heatIndexC,
      createdAt: weather.updatedAt,
      acknowledged: false,
      isTest: true,
    );
    return _present(alert, forceShow: true) ? alert : null;
  }

  Future<void> acknowledge(String alertId) async {
    await initialize();
    final index = _history.indexWhere((entry) => entry.id == alertId);
    if (index < 0) return;

    _history[index] = _history[index].copyWith(acknowledged: true);
    await _persistHistory();
  }

  Future<WeatherData?> checkCurrentConditions() async {
    if (!AppPreferences.instance.heatWarningsEnabled) return null;
    final position = await Geolocator.getLastKnownPosition();
    if (position == null) return null;

    final weather = await WeatherService.fetch(
      position.latitude,
      position.longitude,
    );
    if (DateTime.now().difference(weather.updatedAt).inHours >= 2) return null;
    await evaluate(weather);
    return weather;
  }

  void handleNotificationPayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    _pendingPayload = payload;
    if (heatAlertNavigatorKey.currentState != null) {
      unawaited(showPendingNotification());
    }
  }

  void onAppReady() {
    if (_pendingPayload != null) {
      unawaited(showPendingNotification());
    } else if (_pendingAlert != null) {
      final alert = _pendingAlert!;
      _pendingAlert = null;
      _present(alert);
    }
  }

  Future<void> showPendingNotification() async {
    final payload = _pendingPayload;
    if (payload == null) return;
    _pendingPayload = null;

    final decoded = jsonDecode(payload);
    if (decoded is! Map<String, dynamic>) return;
    final type = decoded['type'];
    if (type != 'heat_emergency' && type != 'heat_emergency_test') return;

    await initialize();
    await _refreshStoredAlerts();
    HeatEmergencyAlert? alert;
    final alertId = decoded['alertId'] as String?;
    if (alertId != null) {
      for (final entry in _history) {
        if (entry.id == alertId) {
          alert = entry;
          break;
        }
      }
    }

    if (type == 'heat_emergency_test') {
      final weather = _weatherFromPayload(decoded);
      final category = HeatIndexService.classify(weather.heatIndexC);
      if (category.index >= HeatIndexCategory.danger.index) {
        alert = _testAlertFromWeather(weather);
      }
    } else {
      alert ??= await evaluate(_weatherFromPayload(decoded), showPopup: false);
    }
    if (alert != null) _present(alert, forceShow: true);
  }

  WeatherData _weatherFromPayload(Map<String, dynamic> data) {
    return WeatherData(
      0,
      0,
      (data['heatIndexC'] as num).toDouble(),
      const [],
      DateTime.parse(data['createdAt'] as String),
    );
  }

  HeatEmergencyAlert _testAlertFromWeather(WeatherData weather) {
    final category = HeatIndexService.classify(weather.heatIndexC);
    final id = 'test-${DateTime.now().microsecondsSinceEpoch}';
    return HeatEmergencyAlert(
      id: id,
      eventId: id,
      category: category,
      heatIndexC: weather.heatIndexC,
      createdAt: weather.updatedAt,
      acknowledged: false,
      isTest: true,
    );
  }

  HeatEmergencyAlert _createAlert(
    String eventId,
    HeatIndexCategory category,
    WeatherData weather,
  ) {
    return HeatEmergencyAlert(
      id: '$eventId-${category.name}',
      eventId: eventId,
      category: category,
      heatIndexC: weather.heatIndexC,
      createdAt: weather.updatedAt,
      acknowledged: false,
    );
  }

  Future<void> _clearActiveEvent() async {
    if (_activeEventId == null) return;
    _activeEventId = null;
    _activeSeverity = -1;
    await _preferences!.remove(_activeEventKey);
    await _preferences!.remove(_activeSeverityKey);
  }

  Future<void> _refreshStoredAlerts() async {
    await _preferences!.reload();
    final savedHistory = _preferences!.getString(_historyKey);
    _history.clear();
    if (savedHistory != null) {
      final decoded = jsonDecode(savedHistory) as List<dynamic>;
      _history
        ..clear()
        ..addAll(
          decoded.map(
            (entry) => HeatEmergencyAlert.fromJson(
              Map<String, dynamic>.from(entry as Map),
            ),
          ),
        );
    }
    _activeEventId = _preferences!.getString(_activeEventKey);
    _activeSeverity = _preferences!.getInt(_activeSeverityKey) ?? -1;
  }

  Future<void> _persistState() async {
    await _preferences!.setString(_activeEventKey, _activeEventId!);
    await _preferences!.setInt(_activeSeverityKey, _activeSeverity);
    await _persistHistory();
  }

  Future<void> _persistHistory() async {
    if (_history.length > _historyLimit) {
      _history.removeRange(0, _history.length - _historyLimit);
    }
    await _preferences!.setString(
      _historyKey,
      jsonEncode(_history.map((entry) => entry.toJson()).toList()),
    );
    notifyListeners();
  }

  bool _present(HeatEmergencyAlert alert, {bool forceShow = false}) {
    if (!forceShow && alert.acknowledged) return false;
    if (_visibleAlertId == alert.id) return true;
    if (alert.isTest && hasVisibleRealEmergencyAlert) return false;
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      _pendingAlert = alert;
      return true;
    }

    final navigator = heatAlertNavigatorKey.currentState;
    final context = heatAlertNavigatorKey.currentContext;
    if (navigator == null || context == null) {
      _pendingAlert = alert;
      return true;
    }

    final previousRoute = _dialogRoute;
    if (previousRoute != null && previousRoute.isActive) {
      navigator.removeRoute(previousRoute);
    }

    _visibleAlertId = alert.id;
    _visibleAlertIsTest = alert.isTest;
    final dialogRoute = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Emergency heat alert',
      barrierColor: Colors.black54,
      builder: (dialogContext) => EmergencyAlertDialog(
        alert: alert,
        onAcknowledge: () => acknowledge(alert.id),
      ),
    );
    _dialogRoute = dialogRoute;
    final dialog = navigator.push(dialogRoute);
    unawaited(
      dialog.whenComplete(() {
        if (_visibleAlertId == alert.id) {
          _visibleAlertId = null;
          _dialogRoute = null;
          _visibleAlertIsTest = false;
          notifyListeners();
        }
      }),
    );
    notifyListeners();
    return true;
  }
}
