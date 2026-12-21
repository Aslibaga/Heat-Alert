import 'dart:async';

import 'package:flutter/material.dart';

import '../services/location_service.dart';
import '../services/weather_service.dart';
import '../services/heat_index_service.dart';
import '../services/heat_emergency_alert_service.dart';
import '../services/heat_notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';

import 'package:url_launcher/url_launcher.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late Future<WeatherData> _future;
  WeatherData? _lastWeather;
  Object? _loadError;
  String? _resolvedCityName;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<WeatherData> _load({bool forceRefresh = false}) async {
    try {
      final pos = await LocationService.getPosition();
      final weather = await WeatherService.fetch(
        pos.latitude,
        pos.longitude,
        locationLabel: 'Current device location',
        forceRefresh: forceRefresh,
      );
      if (mounted) {
        setState(() {
          _lastWeather = weather;
          _loadError = null;
        });
      }

      // Resolve the display name after the weather request has completed.
      unawaited(() async {
        try {
          final city = await LocationService.getCityName(pos)
              .timeout(const Duration(seconds: 4));
          if (mounted && city != null && city.isNotEmpty) {
            setState(() => _resolvedCityName = city);
          }
        } catch (_) {
          // A missing city label must not delay or fail weather display.
        }
      }());

      try {
        await HeatEmergencyAlertService.instance.evaluate(weather);
        await HeatNotificationService.checkAndNotify(weather: weather);
      } catch (error, stackTrace) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'heat alert monitoring',
            context: ErrorDescription(
              'while evaluating real-world heat alerts from Weather',
            ),
          ),
        );
      }
      return weather;
    } catch (error) {
      if (mounted) setState(() => _loadError = error);
      rethrow;
    }
  }

  void _refresh() {
    setState(() {
      _future = _load(forceRefresh: true);
    });
  }

  Future<void> _resolveLocationError(Object? error) async {
    if (error is LocationAccessException) {
      final opened = error.permanentlyDenied
          ? await LocationService.openAppSettings()
          : error.locationServicesDisabled
          ? await LocationService.openSettings()
          : false;
      if (opened) return;
    }
    _refresh();
  }

  String _errorMessage(Object? error) {
    if (error is LocationAccessException) {
      if (error.permanentlyDenied) {
        return 'Location permission is disabled for Heat Alert. Allow it in app settings to load local weather.';
      }
      if (error.locationServicesDisabled) {
        return 'Turn on device location to load local weather.';
      }
      return 'Location permission is needed to load local weather.';
    }
    return 'Could not load weather. Check your internet connection and try again.';
  }

  String _updatedAt(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Icon(icon, size: 19, color: AppColors.secondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _openLink(String label, String url) {
    return TextButton.icon(
      onPressed: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      icon: const Icon(Icons.open_in_new_rounded, size: 17),
      label: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return HeatScreen(
      title: 'Live Weather',
      subtitle: 'Local conditions and heat index',
      actions: [
        IconButton(
          tooltip: 'Refresh weather',
          icon: const Icon(Icons.refresh_rounded),
          onPressed: _refresh,
        ),
      ],
      centerContent: true,
      child: FutureBuilder<WeatherData>(
        future: _future,
        builder: (context, snapshot) {
          final weather = snapshot.data ?? _lastWeather;
          final error = snapshot.error ?? _loadError;
          if (weather == null &&
              snapshot.connectionState == ConnectionState.waiting) {
            return const HeatLoading(message: 'Loading live weather');
          }
          if (weather == null) {
            return HeatMessage(
              icon: Icons.cloud_off_outlined,
              title: 'Weather is unavailable',
              message: _errorMessage(error),
              action: FilledButton.icon(
                onPressed: () => _resolveLocationError(error),
                icon: Icon(
                  error is LocationAccessException
                      ? Icons.settings_outlined
                      : Icons.refresh_rounded,
                ),
                label: Text(
                  error is LocationAccessException
                      ? 'Location settings'
                      : 'Try again',
                ),
              ),
            );
          }

          final category = HeatIndexService.classify(weather.heatIndexC);
          final risk = HeatRisk.fromCategory(category);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (snapshot.hasError || _loadError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InfoBanner(
                    icon: Icons.cloud_sync_outlined,
                    message: 'Refresh failed. Showing the last successful weather reading.',
                    color: AppColors.warningAmber,
                  ),
                ),
              GlassSurface(
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconBadge(
                            icon: Icons.wb_sunny_outlined,
                            color: AppColors.secondary,
                            size: 40,
                            radius: 12,
                            iconSize: 21,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'HEAT INDEX RIGHT NOW',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.6,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          RiskPill(
                            label: risk.label,
                            color: risk.color,
                            icon: risk.icon,
                            compact: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              weather.heatIndexC.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 64,
                                height: 0.95,
                                letterSpacing: -2.5,
                                fontWeight: FontWeight.w900,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 4,
                                bottom: 7,
                              ),
                              child: Text(
                                '°C',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        HeatIndexService.name(category),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: risk.resolve(context),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        HeatIndexService.recommendation(category),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Calculated heat index from live weather data',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GlassSurface(
                borderRadius: BorderRadius.circular(18),
                blurSigma: 10,
                child: Column(
                  children: [
                    _detailRow(
                      Icons.thermostat_rounded,
                      'Air temperature',
                      '${weather.tempC.toStringAsFixed(1)}°C',
                    ),
                    const SoftDivider(indent: 43),
                    _detailRow(
                      Icons.water_drop_outlined,
                      'Humidity',
                      '${weather.humidity.toStringAsFixed(0)}%',
                    ),
                    const SoftDivider(indent: 43),
                    _detailRow(
                      Icons.air_rounded,
                      'Wind speed',
                      weather.windSpeedKmh == null
                          ? 'Unavailable'
                          : '${weather.windSpeedKmh!.round()} km/h',
                    ),
                    const SoftDivider(indent: 43),
                    _detailRow(
                      Icons.cloud_outlined,
                      'Current condition',
                      WeatherService.conditionName(weather.weatherCode),
                    ),
                  ],
                ),
              ),
              if (weather.heatIndexUsesAirTemperatureFallback) ...[
                const SizedBox(height: 12),
                InfoBanner(
                  icon: Icons.info_outline_rounded,
                  message: 'At this low air temperature, the heat-index formula returns the air temperature. Matching values are expected.',
                  color: AppColors.secondary,
                ),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 12, 4, 2),
                child: Text(
                  '${_resolvedCityName ?? weather.locationLabel} · Open-Meteo · Last successful update ${_updatedAt(weather.updatedAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 10.5),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
                child: Text(
                  'This is not an official PAGASA station observation. Classifications follow DOST-PAGASA thresholds. Confirm official advisories at PAGASA.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 10.5,
                    height: 1.4,
                  ),
                ),
              ),
              GlassSurface(
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(15, 15, 15, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const IconBadge(
                            icon: Icons.health_and_safety_outlined,
                            color: AppColors.safetyGreen,
                            size: 36,
                            radius: 11,
                            iconSize: 19,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'Health effects and safety guidance',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        HeatIndexService.recommendation(category),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        'Drink plenty of water, limit strenuous outdoor activity, wear light and appropriate clothing, use a hat or umbrella, and schedule outdoor work during cooler hours. Move anyone with severe symptoms to shade and seek immediate medical help.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        children: [
                          _openLink(
                            'Official PAGASA Heat Index',
                            'https://www.pagasa.dost.gov.ph/weather/heat-index/',
                          ),
                          _openLink(
                            'PAGASA Heat Index Monitoring',
                            'https://src.panahon.gov.ph/pubfiles/cad/iaas/ihif_new.html',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
