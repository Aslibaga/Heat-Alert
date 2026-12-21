import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;

import '../data/guides_data.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import '../services/heat_index_service.dart';
import '../services/app_preferences.dart';
import '../services/heat_notification_service.dart';
import '../services/heat_emergency_alert_service.dart';
import '../theme/app_theme.dart';
import '../widgets/main_navigation.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';
import '../widgets/app_logo.dart';
import 'guide_screen.dart';
import 'guides_page.dart';
import 'hotlines_screen.dart';
import 'weather_screen.dart';
import 'checklist_screen.dart';
import 'crops_screen.dart';
import 'dry_spell_screen.dart';
import 'heat_illness_screen.dart';
import 'map_screen.dart';
import 'readiness_screen.dart';
import 'what_is_elnino_screen.dart';
import 'alerts_screen.dart';
import 'simulation_testing_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late Future<WeatherData> _weather;
  WeatherData? _latestWeather;
  Object? _weatherError;
  String? _locationWarning;
  String? _resolvedCityName;
  Timer? _weatherRefreshTimer;

  static const Color _brand = AppColors.primary;
  static const Color _orange = AppColors.secondary;
  Color get _ink => Theme.of(context).colorScheme.onSurface;
  Color get _muted => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get _line => Theme.of(context).colorScheme.outlineVariant;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _weather = _loadWeather();
    _startWeatherRefreshTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestLocationOnStartup();
      _showHeatNotificationPrompt();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _weatherRefreshTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startWeatherRefreshTimer();
      _refreshWeather();
    } else {
      _weatherRefreshTimer?.cancel();
      _weatherRefreshTimer = null;
    }
  }

  void _startWeatherRefreshTimer() {
    _weatherRefreshTimer ??= Timer.periodic(const Duration(minutes: 15), (_) {
      if (mounted &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _refreshWeather();
      }
    });
  }

  void _refreshWeather() {
    if (!mounted) return;
    setState(() {
      _weather = _loadWeather(forceRefresh: true);
    });
  }

  Future<void> _requestLocationOnStartup() async {
    final enabled = await LocationService.isEnabled();
    if (!mounted || enabled) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.location_on_outlined,
          size: 38,
          color: Theme.of(dialogContext).colorScheme.primary,
        ),
        title: const Text('Turn on location'),
        content: const Text(
          'Location is needed to show accurate weather and nearby emergency help.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Not now'),
          ),
          FilledButton.icon(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await LocationService.openSettings();
            },
            icon: const Icon(Icons.settings),
            label: const Text('Open settings'),
          ),
        ],
      ),
    );
  }

  Future<void> _showHeatNotificationPrompt() async {
    final preferences = AppPreferences.instance;
    if (preferences.heatNotificationDecision != null || !mounted) return;

    final choice = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.notifications_active_outlined,
          color: Theme.of(dialogContext).colorScheme.primary,
          size: 38,
        ),
        title: const Text('Stay Safe from Extreme Heat!'),
        content: const Text(
          'Would you like to receive automatic heat index warning notifications based on official DOST-PAGASA heat index classifications?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Maybe Later'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Enable Notifications'),
          ),
        ],
      ),
    );

    if (choice == true) {
      await preferences.setHeatNotificationDecision(true);
      await preferences.setHeatWarningsEnabled(true);
      final granted = await HeatNotificationService.requestPermission();
      if (!granted && mounted) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Notification permission needed'),
            content: const Text(
              'Heat alerts are enabled in the app, but Android notifications are disabled. Open Android Settings > Apps > Heat Alert > Notifications and enable them.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } else if (choice == false) {
      await preferences.setHeatNotificationDecision(false);
      await preferences.setHeatWarningsEnabled(false);
    }
  }

  Future<WeatherData> _loadWeather({bool forceRefresh = false}) async {
    late final WeatherData weather;
    try {
      final pos = await LocationService.getPosition();

      // Fetch weather immediately. City-name reverse geocoding is cosmetic and
      // must never block the real-time readings from appearing on Home.
      weather = await WeatherService.fetch(
        pos.latitude,
        pos.longitude,
        locationLabel: 'Current device location',
        forceRefresh: forceRefresh,
      );
      if (mounted) {
        setState(() {
          _latestWeather = weather;
          _weatherError = null;
          _locationWarning = null;
        });
      }

      unawaited(() async {
        try {
          final city = await LocationService.getCityName(pos)
              .timeout(const Duration(seconds: 4));
          if (mounted && city != null && city.isNotEmpty) {
            setState(() => _resolvedCityName = city);
          }
        } catch (_) {
          // Weather is already available; city resolution is optional.
        }
      }());
    } catch (error) {
      if (mounted) setState(() => _weatherError = error);
      rethrow;
    }

    try {
      await HeatEmergencyAlertService.instance.evaluate(weather);
    } catch (error, stackTrace) {
      _reportWeatherProcessingError(
        error,
        stackTrace,
        'while evaluating real-world heat alerts',
      );
    }
    try {
      await HeatNotificationService.checkAndNotify(weather: weather);
    } catch (error, stackTrace) {
      _reportWeatherProcessingError(
        error,
        stackTrace,
        'while checking real-world heat notifications',
      );
    }
    return weather;
  }

  void _reportWeatherProcessingError(
    Object error,
    StackTrace stackTrace,
    String description,
  ) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'heat alert monitoring',
        context: ErrorDescription(description),
      ),
    );
  }

  Future<void> _resolveWeatherError() async {
    final error = _weatherError;
    if (error is LocationAccessException) {
      final opened = error.permanentlyDenied
          ? await LocationService.openAppSettings()
          : error.locationServicesDisabled
          ? await LocationService.openSettings()
          : false;
      if (opened) return;
    }
    _refreshWeather();
  }

  String _weatherErrorMessage(Object? error) {
    if (error is LocationAccessException) {
      if (error.permanentlyDenied) {
        return 'Location permission is disabled for Heat Alert. Allow it in app settings to load local weather.';
      }
      if (error.locationServicesDisabled) {
        return 'Turn on device location to load local weather.';
      }
      return 'Location permission is needed to load local weather.';
    }
    return 'Weather is unavailable. Check your connection and try again.';
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget _withWeather(
    Widget Function(
      BuildContext context,
      WeatherData? weather,
      bool isLoading,
      bool hasError,
    )
    builder,
  ) {
    return FutureBuilder<WeatherData>(
      future: _weather,
      builder: (context, snapshot) => builder(
        context,
        snapshot.data ?? _latestWeather,
        snapshot.connectionState == ConnectionState.waiting &&
            _latestWeather == null,
        snapshot.hasError || _weatherError != null,
      ),
    );
  }

  String _updatedAt(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  IconData _weatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny_outlined;
    if (code <= 3) return Icons.cloud_outlined;
    if (code == 45 || code == 48) return Icons.foggy;
    if (code >= 95) return Icons.thunderstorm_outlined;
    if (code >= 51 && code <= 67 || code >= 80 && code <= 82) {
      return Icons.grain_rounded;
    }
    if (code >= 71 && code <= 77 || code == 85 || code == 86) {
      return Icons.ac_unit_rounded;
    }
    return Icons.cloud_outlined;
  }

  String _locationText(WeatherData? weather) {
    return _resolvedCityName ??
        (weather == null || weather.locationLabel.isEmpty
            ? 'Local weather monitoring'
            : weather.locationLabel);
  }

  Widget _brandMark({double size = 34}) {
    return AppLogo(size: size);
  }

  Widget _appBarTitle() {
    return Row(
      children: [
        _brandMark(),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Heat Alert',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                _locationText(_latestWeather),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10.5, height: 1.1, color: _muted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _weatherAndHeatCard() {
    return _withWeather((context, weather, isLoading, hasError) {
      final category = weather == null
          ? HeatIndexCategory.notHazardous
          : HeatIndexService.classify(weather.heatIndexC);
      final risk = HeatRisk.fromCategory(category);

      return GlassSurface(
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _open(const WeatherScreen()),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CURRENT HEAT INDEX',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.55,
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  weather == null
                                      ? '--'
                                      : weather.heatIndexC.toStringAsFixed(1),
                                  style: TextStyle(
                                    color: _ink,
                                    fontSize: 54,
                                    fontWeight: FontWeight.w900,
                                    height: 0.95,
                                    letterSpacing: -2.2,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: 3,
                                    bottom: 6,
                                  ),
                                  child: Text(
                                    '°C',
                                    style: TextStyle(
                                      color: _ink,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 7),
                          Row(
                            children: [
                              Icon(
                                Icons.thermostat_rounded,
                                size: 14,
                                color: _orange,
                              ),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  weather == null
                                      ? 'Air temperature unavailable'
                                      : 'Air ${weather.tempC.toStringAsFixed(1)}°C',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (weather == null)
                          RiskPill(
                            label: isLoading ? 'Updating' : 'Unavailable',
                            color: isLoading
                                ? AppColors.secondary
                                : AppColors.mutedText,
                            icon: isLoading
                                ? Icons.sync_rounded
                                : Icons.cloud_off_outlined,
                          )
                        else
                          RiskPill(
                            label: '${risk.label} risk',
                            color: risk.color,
                            icon: risk.icon,
                            compact: false,
                          ),
                        const SizedBox(height: 5),
                        Text(
                          weather == null
                              ? 'Waiting for live data'
                              : HeatIndexService.name(category),
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _muted,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: MetricTile(
                        icon: Icons.water_drop_outlined,
                        label: 'HUMIDITY',
                        value: weather == null
                            ? '--'
                            : '${weather.humidity.round()}%',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: MetricTile(
                        icon: Icons.device_thermostat_rounded,
                        label: 'AIR TEMP',
                        value: weather == null
                            ? '--'
                            : '${weather.tempC.toStringAsFixed(1)}°C',
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: (weather == null ? AppColors.secondary : risk.color)
                        .withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color:
                          (weather == null ? AppColors.secondary : risk.color)
                              .withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 17,
                        color: weather == null
                            ? AppColors.secondary
                            : risk.color,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          weather == null
                              ? (hasError
                                    ? _weatherErrorMessage(_weatherError)
                                    : 'Heat guidance will appear when local weather data is available.')
                              : HeatIndexService.recommendation(category),
                          style: TextStyle(
                            color: _ink,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (weather?.heatIndexUsesAirTemperatureFallback ?? false) ...[
                  const SizedBox(height: 7),
                  Text(
                    'At this low air temperature, the heat-index formula returns the air temperature. Matching values are expected.',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 10.5,
                      height: 1.35,
                    ),
                  ),
                ],
                if (weather == null && hasError) ...[
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _resolveWeatherError,
                      icon: Icon(
                        _weatherError is LocationAccessException &&
                                ((_weatherError as LocationAccessException)
                                        .permanentlyDenied ||
                                    (_weatherError as LocationAccessException)
                                        .locationServicesDisabled)
                            ? Icons.settings_outlined
                            : Icons.refresh_rounded,
                        size: 17,
                      ),
                      label: Text(
                        _weatherError is LocationAccessException &&
                                ((_weatherError as LocationAccessException)
                                        .permanentlyDenied ||
                                    (_weatherError as LocationAccessException)
                                        .locationServicesDisabled)
                            ? 'Location settings'
                            : 'Try again',
                      ),
                    ),
                  ),
                ],
                if (_locationWarning != null && weather != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _locationWarning!,
                    style: TextStyle(color: _muted, fontSize: 11),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 13, color: _muted),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        '${_locationText(weather)} · '
                        '${weather == null ? (isLoading ? 'Loading live local weather' : 'Weather data unavailable') : 'Updated ${_updatedAt(weather.updatedAt)} · Open-Meteo${hasError ? ' · showing last successful reading' : ''}'}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: _muted, fontSize: 9.5),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, size: 18, color: _muted),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _forecastCalendar() {
    return FutureBuilder<WeatherData>(
      future: _weather,
      builder: (context, snapshot) {
        final forecast =
            snapshot.data?.forecast ?? _latestWeather?.forecast ?? const [];
        final currentHumidity =
            (snapshot.data ?? _latestWeather)?.humidity ?? 0.0;
        if (forecast.isEmpty) {
          if (snapshot.connectionState != ConnectionState.waiting) {
            return const SizedBox.shrink();
          }
          return GlassSurface(
            child: SizedBox(
              height: 96,
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _orange,
                  ),
                ),
              ),
            ),
          );
        }

        const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        const months = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];

        return GlassSurface(
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '7-DAY HEAT RISK FORECAST',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.35,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _open(const WeatherScreen()),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text('Details'),
                    ),
                  ],
                ),
                Text(
                  'Predicted heat risk from the forecast high and current humidity. Actual conditions may vary.',
                  style: TextStyle(color: _muted, fontSize: 10.5, height: 1.35),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 146,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: forecast.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final day = forecast[index];
                      final isToday =
                          index == 0 ||
                          DateUtils.isSameDay(day.date, DateTime.now());
                      // Estimate forecast heat index using the daily high
                      // temperature and current humidity (the API does not
                      // provide forecast humidity).
                      final forecastHeatIndex =
                          WeatherService.computeHeatIndexC(
                            day.highC,
                            currentHumidity,
                          );
                      final forecastCategory = HeatIndexService.classify(
                        forecastHeatIndex,
                      );
                      final risk = HeatRisk.fromCategory(forecastCategory);

                      return Container(
                        width: 102,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          gradient: isToday
                              ? LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.champagne.withValues(alpha: 0.55),
                                    Colors.white.withValues(alpha: 0.86),
                                  ],
                                )
                              : null,
                          color: isToday
                              ? null
                              : (Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white.withValues(alpha: 0.05)
                                    : Colors.white.withValues(alpha: 0.55)),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isToday
                                ? AppColors.primary.withValues(alpha: 0.45)
                                : _line,
                            width: isToday ? 1.4 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              isToday
                                  ? 'TODAY'
                                  : weekdays[day.date.weekday - 1],
                              maxLines: 1,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 9.5,
                                letterSpacing: 0.5,
                                fontWeight: FontWeight.w900,
                                color: isToday ? AppColors.primary : _ink,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              '${months[day.date.month - 1]} ${day.date.day}',
                              maxLines: 1,
                              style: TextStyle(fontSize: 9.5, color: _muted),
                            ),
                            const SizedBox(height: 7),
                            Icon(
                              _weatherIcon(day.weatherCode),
                              color: risk.color,
                              size: 22,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${forecastHeatIndex.toStringAsFixed(0)}°C',
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: _ink,
                              ),
                            ),
                            const SizedBox(height: 5),
                            RiskPill(
                              label: risk.label,
                              color: risk.color,
                              compact: true,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _safetyAdvisory() {
    return _withWeather((context, weather, isLoading, hasError) {
      final category = weather == null
          ? null
          : HeatIndexService.classify(weather.heatIndexC);
      final risk = category == null ? null : HeatRisk.fromCategory(category);
      final severity = risk?.resolve(context) ?? AppColors.secondary;

      return GlassSurface(
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconBadge(
                    icon: Icons.health_and_safety_outlined,
                    color: severity,
                    size: 40,
                    radius: 12,
                    iconSize: 21,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SAFETY ADVISORY',
                          style: TextStyle(
                            color: severity,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.7,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          weather == null
                              ? 'Preparedness guidance'
                              : HeatIndexService.name(category!),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (risk != null) ...[
                    const SizedBox(width: 6),
                    RiskPill(
                      label: risk.label,
                      color: risk.color,
                      icon: risk.icon,
                      compact: true,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 11),
              Text(
                weather == null
                    ? (hasError
                          ? 'Weather data is unavailable. Follow current official local advisories.'
                          : 'Loading heat-safety guidance for your area.')
                    : HeatIndexService.recommendation(category!),
                style: TextStyle(color: _ink, fontSize: 13, height: 1.45),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _open(const HeatIllnessScreen()),
                  icon: const Icon(Icons.menu_book_outlined, size: 18),
                  label: const Text('Heat First Aid Quick Guide'),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _sectionHeading(
    String title, {
    VoidCallback? onAction,
    String actionLabel = 'View all',
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: _muted,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: _ink,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                visualDensity: VisualDensity.compact,
              ),
              child: Text(actionLabel),
            ),
        ],
      ),
    );
  }

  Widget _exploreSection() {
    const items = [
      (
        'Rain & Dry Days',
        'Rainfall outlook and dry-spell guidance',
        Icons.water_drop_outlined,
        _brand,
        DrySpellScreen.new,
      ),
      (
        'Heat First Aid',
        'Recognize and respond to heat illness',
        Icons.health_and_safety_outlined,
        _orange,
        HeatIllnessScreen.new,
      ),
      (
        'Help Map',
        'Nearby hospitals and emergency support',
        Icons.location_on_outlined,
        AppColors.secondary,
        MapScreen.new,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('Explore', onAction: () => _open(const GuidesPage())),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 620
                ? 3
                : constraints.maxWidth >= 420
                ? 2
                : 1;
            const spacing = 10.0;
            final itemWidth =
                (constraints.maxWidth - (columns - 1) * spacing) / columns;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final item in items)
                  SizedBox(
                    width: itemWidth,
                    child: GlassSurface(
                      borderRadius: BorderRadius.circular(18),
                      blurSigma: 10,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _open(item.$5()),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 86),
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              IconBadge(
                                icon: item.$3,
                                color: item.$4,
                                size: 40,
                                radius: 12,
                                iconSize: 21,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      item.$1,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: _ink,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      item.$2,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: _muted,
                                        fontSize: 10.5,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                                color: _muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _drawer() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Drawer(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      child: GlassSurface(
        borderRadius: BorderRadius.zero,
        blurSigma: 20,
        elevated: false,
        child: SafeArea(
          child: Column(
            children: [
              _drawerHeader(),
              Expanded(
                child: ListView(
                  scrollCacheExtent: const ScrollCacheExtent.pixels(0),
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
                  children: [
                    _drawerAction(
                      icon: Icons.home_rounded,
                      title: 'Home',
                      subtitle: 'Weather and daily preparation tips',
                      color: AppColors.primary,
                      active: true,
                      onTap: () => Navigator.pop(context),
                    ),
                    _drawerAction(
                      icon: Icons.phone_in_talk_rounded,
                      title: 'Emergency hotlines',
                      subtitle: 'Get help quickly',
                      color: AppColors.emergencyRed,
                      onTap: () {
                        Navigator.pop(context);
                        _open(const HotlinesScreen());
                      },
                    ),
                    _drawerAction(
                      icon: Icons.fact_check_rounded,
                      title: 'Am I Prepared?',
                      subtitle: 'Check your household readiness',
                      color: AppColors.safetyGreen,
                      onTap: () {
                        Navigator.pop(context);
                        _open(const ReadinessScreen());
                      },
                    ),
                    _drawerAction(
                      icon: Icons.task_alt_rounded,
                      title: 'My Checklist',
                      subtitle: 'Track your preparation tasks',
                      color: AppColors.secondary,
                      onTap: () {
                        Navigator.pop(context);
                        _open(const ChecklistScreen());
                      },
                    ),
                    _drawerAction(
                      icon: Icons.public_rounded,
                      title: 'What is El Niño?',
                      subtitle: 'Facts, myths, and useful information',
                      color: AppColors.primary,
                      onTap: () {
                        Navigator.pop(context);
                        _open(const WhatIsElNinoScreen());
                      },
                    ),
                    _drawerSectionLabel('LEARN AND PREPARE'),
                    _quickGuidesAction(),
                    _drawerSectionLabel('DEVELOPER / TESTING'),
                    _drawerAction(
                      icon: Icons.science_outlined,
                      title: 'Simulation Testing',
                      subtitle: 'Test heat levels and notifications',
                      color: AppColors.primary,
                      onTap: () {
                        Navigator.pop(context);
                        _open(const SimulationTestingScreen());
                      },
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Heat Alert · Stay informed, stay prepared',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.45)
                              : AppColors.mutedText,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _drawerHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.secondary],
        ),
        borderRadius: BorderRadius.only(bottomRight: Radius.circular(28)),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -30,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.champagne.withValues(alpha: 0.16),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
            child: Row(
              children: [
                const AppLogo(size: 52, glow: false),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Heat Alert',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Stay informed. Stay prepared.',
                        maxLines: 2,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: 12,
                          height: 1.25,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 9, 8, 6),
      child: Row(
        children: [
          Expanded(child: Divider(color: _line, height: 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              text,
              style: TextStyle(
                color: _muted,
                fontSize: 9.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
          ),
          Expanded(child: Divider(color: _line, height: 1)),
        ],
      ),
    );
  }

  Widget _quickGuidesAction() {
    const color = AppColors.secondary;

    return Container(
      margin: const EdgeInsets.only(top: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _line),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        leading: IconBadge(
          icon: Icons.menu_book_rounded,
          color: color,
          size: 38,
          radius: 11,
          iconSize: 20,
        ),
        title: const Text(
          'Quick Guides',
          style: TextStyle(fontWeight: FontWeight.w800, height: 1.15),
        ),
        iconColor: color,
        collapsedIconColor: color,
        children: [
          ...guides.map((guide) {
            return _quickGuideItem(
              title: guide.title,
              icon: guide.icon,
              color: guide.color,
              onTap: () => _open(GuideScreen(guide: guide)),
            );
          }),
          _quickGuideItem(
            title: 'How to Plant',
            icon: Icons.agriculture_rounded,
            color: AppColors.secondary,
            onTap: () => _open(const CropsScreen()),
          ),
        ],
      ),
    );
  }

  Widget _quickGuideItem({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 2,
          ),
          leading: IconBadge(
            icon: icon,
            color: color,
            size: 34,
            radius: 10,
            iconSize: 19,
          ),
          title: Text(
            title,
            maxLines: null,
            style: const TextStyle(fontWeight: FontWeight.w700, height: 1.25),
          ),
          trailing: Icon(Icons.chevron_right_rounded, size: 20, color: _muted),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onTap: () {
            Navigator.pop(context);
            onTap();
          },
        ),
      ),
    );
  }

  Widget _drawerAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    bool active = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color: active
            ? color.withValues(alpha: isDark ? 0.16 : 0.09)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: active
                    ? color.withValues(alpha: 0.18)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                IconBadge(
                  icon: icon,
                  color: color,
                  size: 38,
                  radius: 11,
                  iconSize: 19,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: null,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          fontSize: 13.5,
                          color: active ? color : _ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: null,
                        style: TextStyle(
                          fontSize: 11,
                          color: _muted,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 19, color: _muted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HeatScreen(
      scaffoldKey: _scaffoldKey,
      centerContent: true,
      leading: IconButton(
        tooltip: 'Open navigation menu',
        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        icon: const Icon(Icons.menu_rounded),
      ),
      titleWidget: _appBarTitle(),
      actions: [
        IconButton(
          tooltip: 'Refresh weather',
          onPressed: _refreshWeather,
          icon: const Icon(Icons.refresh_rounded),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 2),
          child: Badge(
            smallSize: 7,
            backgroundColor: AppColors.primary,
            child: IconButton(
              tooltip: 'View alerts',
              onPressed: () => _open(const AlertsScreen()),
              icon: const Icon(Icons.notifications_none_rounded),
            ),
          ),
        ),
      ],
      drawer: _drawer(),
      bottomNavigationBar: const MainNavigationBar(currentTab: MainTab.home),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: [
          _weatherAndHeatCard(),
          const SizedBox(height: 16),
          _forecastCalendar(),
          const SizedBox(height: 16),
          _safetyAdvisory(),
          const SizedBox(height: 20),
          _exploreSection(),
        ],
      ),
    );
  }
}
