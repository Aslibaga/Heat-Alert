import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How the app chooses between the light and dark themes.
///
/// [system] follows the phone's appearance setting; [light] and [dark] are
/// explicit overrides chosen from Settings.
enum AppThemeMode { system, light, dark }

class AppPreferences extends ChangeNotifier {
  static final AppPreferences instance = AppPreferences._();

  AppPreferences._();

  SharedPreferences? _prefs;

  bool pushNotifications = true;
  bool weatherAlerts = true;
  bool waterShortageAlerts = true;
  AppThemeMode themeMode = AppThemeMode.system;
  String language = 'English';
  bool heatWarningsEnabled = true;
  bool cautionAlerts = true;
  bool extremeCautionAlerts = true;
  bool dangerAlerts = true;
  bool extremeDangerAlerts = true;
  bool? heatNotificationDecision;
  String? lastHeatCategory;

  /// Backwards-compatible view of [themeMode] for older callers.
  bool get darkMode => themeMode == AppThemeMode.dark;

  Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
    await Future.wait([
      _prefs!.remove('auth_accounts'),
      _prefs!.remove('auth_session_email'),
      _prefs!.remove('auth_remember_session'),
      _prefs!.remove('account_password_hash'),
      _prefs!.remove('profile_name'),
      _prefs!.remove('profile_email'),
      _prefs!.remove('profile_information'),
    ]);
    pushNotifications = _prefs!.getBool('push_notifications') ?? true;
    weatherAlerts = _prefs!.getBool('weather_alerts') ?? true;
    waterShortageAlerts = _prefs!.getBool('water_shortage_alerts') ?? true;
    themeMode = _readThemeMode();
    language = _prefs!.getString('language') ?? 'English';
    heatWarningsEnabled = _prefs!.getBool('heat_warnings_enabled') ?? true;
    cautionAlerts = _prefs!.getBool('heat_caution_alerts') ?? true;
    extremeCautionAlerts =
        _prefs!.getBool('heat_extreme_caution_alerts') ?? true;
    dangerAlerts = _prefs!.getBool('heat_danger_alerts') ?? true;
    extremeDangerAlerts = _prefs!.getBool('heat_extreme_danger_alerts') ?? true;
    if (_prefs!.containsKey('heat_notification_decision')) {
      heatNotificationDecision = _prefs!.getBool('heat_notification_decision');
    }
    lastHeatCategory = _prefs!.getString('last_heat_category');
    notifyListeners();
  }

  Future<void> setPushNotifications(bool value) async {
    pushNotifications = value;
    await _prefs!.setBool('push_notifications', value);
    notifyListeners();
  }

  Future<void> setWeatherAlerts(bool value) async {
    weatherAlerts = value;
    await _prefs!.setBool('weather_alerts', value);
    notifyListeners();
  }

  Future<void> setWaterShortageAlerts(bool value) async {
    waterShortageAlerts = value;
    await _prefs!.setBool('water_shortage_alerts', value);
    notifyListeners();
  }

  AppThemeMode _readThemeMode() {
    final saved = _prefs!.getString('theme_mode');
    if (saved != null) {
      for (final mode in AppThemeMode.values) {
        if (mode.name == saved) return mode;
      }
    }
    // Migrate the legacy dark-mode boolean when it was explicitly stored.
    if (_prefs!.containsKey('dark_mode')) {
      return _prefs!.getBool('dark_mode') ?? false
          ? AppThemeMode.dark
          : AppThemeMode.light;
    }
    return AppThemeMode.system;
  }

  Future<void> setThemeMode(AppThemeMode value) async {
    themeMode = value;
    await _prefs!.setString('theme_mode', value.name);
    notifyListeners();
  }

  /// Kept for older callers; prefers [setThemeMode] for new UI.
  Future<void> setDarkMode(bool value) async {
    await setThemeMode(value ? AppThemeMode.dark : AppThemeMode.light);
  }

  Future<void> setLanguage(String value) async {
    language = value;
    await _prefs!.setString('language', value);
    notifyListeners();
  }

  Future<void> setHeatWarningsEnabled(bool value) async {
    heatWarningsEnabled = value;
    await _prefs!.setBool('heat_warnings_enabled', value);
    notifyListeners();
  }

  Future<void> setHeatNotificationDecision(bool? value) async {
    heatNotificationDecision = value;
    if (value == null) {
      await _prefs!.remove('heat_notification_decision');
    } else {
      await _prefs!.setBool('heat_notification_decision', value);
    }
    notifyListeners();
  }

  Future<void> setCategoryAlert(String category, bool value) async {
    switch (category) {
      case 'Caution':
        cautionAlerts = value;
        await _prefs!.setBool('heat_caution_alerts', value);
      case 'Extreme Caution':
        extremeCautionAlerts = value;
        await _prefs!.setBool('heat_extreme_caution_alerts', value);
      case 'Danger':
        dangerAlerts = value;
        await _prefs!.setBool('heat_danger_alerts', value);
      case 'Extreme Danger':
        extremeDangerAlerts = value;
        await _prefs!.setBool('heat_extreme_danger_alerts', value);
    }
    notifyListeners();
  }

  Future<void> setLastHeatCategory(String value) async {
    lastHeatCategory = value;
    await _prefs!.setString('last_heat_category', value);
  }

  bool categoryEnabled(dynamic category) {
    switch (category.toString()) {
      case 'HeatIndexCategory.caution':
        return cautionAlerts;
      case 'HeatIndexCategory.extremeCaution':
        return extremeCautionAlerts;
      case 'HeatIndexCategory.danger':
        return dangerAlerts;
      case 'HeatIndexCategory.extremeDanger':
        return extremeDangerAlerts;
      default:
        return true;
    }
  }
}
