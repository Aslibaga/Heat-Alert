import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'heat_index_service.dart';

class WeatherData {
  final double tempC;
  final double humidity;
  final double heatIndexC;
  final List<DailyForecast> forecast;
  final DateTime updatedAt;
  final String locationLabel;
  final int? weatherCode;
  final double? windSpeedKmh;

  WeatherData(
    this.tempC,
    this.humidity,
    this.heatIndexC, [
    this.forecast = const [],
    DateTime? observedAt,
    this.locationLabel = 'Device location',
    this.weatherCode,
    this.windSpeedKmh,
  ]) : updatedAt = observedAt ?? DateTime.now();

  String get level =>
      HeatIndexService.name(HeatIndexService.classify(heatIndexC));

  bool get heatIndexUsesAirTemperatureFallback =>
      WeatherService.usesAirTemperatureFallback(tempC);
}

class DailyForecast {
  final DateTime date;
  final double highC;
  final double lowC;
  final double precipitationChance;
  final int weatherCode;

  const DailyForecast(
    this.date,
    this.highC,
    this.lowC,
    this.precipitationChance,
    this.weatherCode,
  );
}

class WeatherService {
  static const _cacheLifetime = Duration(minutes: 5);
  static final Map<String, _WeatherCacheEntry> _cache = {};
  static final Map<String, Future<WeatherData>> _inFlight = {};

  static bool usesAirTemperatureFallback(double temperatureC) =>
      temperatureC * 9 / 5 + 32 < 80;

  static double computeHeatIndexC(double tc, double rh) {
    final t = tc * 9 / 5 + 32; // to Fahrenheit
    if (usesAirTemperatureFallback(tc)) return tc;
    final hi =
        -42.379 +
        2.04901523 * t +
        10.14333127 * rh -
        0.22475541 * t * rh -
        0.00683783 * t * t -
        0.05481717 * rh * rh +
        0.00122874 * t * t * rh +
        0.00085282 * t * rh * rh -
        0.00000199 * t * t * rh * rh;
    return (hi - 32) * 5 / 9; // back to Celsius
  }

  static Future<WeatherData> fetch(
    double lat,
    double lon, {
    String locationLabel = 'Current device location',
    bool forceRefresh = false,
    http.Client? client,
  }) async {
    final key =
        '${lat.toStringAsFixed(5)},${lon.toStringAsFixed(5)},'
        '${client == null ? 0 : identityHashCode(client)}';
    final pending = _inFlight[key];
    if (pending != null) {
      return _withLocationLabel(await pending, locationLabel);
    }

    final cached = _cache[key];
    if (!forceRefresh &&
        cached != null &&
        DateTime.now().difference(cached.fetchedAt) < _cacheLifetime) {
      return _withLocationLabel(cached.weather, locationLabel);
    }

    final request = _fetch(lat, lon, locationLabel, client);
    _inFlight[key] = request;
    try {
      final weather = await request;
      _cache[key] = _WeatherCacheEntry(weather, DateTime.now());
      return weather;
    } finally {
      if (identical(_inFlight[key], request)) {
        _inFlight.remove(key);
      }
    }
  }

  static Future<WeatherData> _fetch(
    double lat,
    double lon,
    String locationLabel,
    http.Client? client,
  ) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$lat',
      'longitude': '$lon',
      'current':
          'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max',
      'forecast_days': '7',
      'timezone': 'auto',
      'wind_speed_unit': 'kmh',
    });
    final res = await (client == null ? http.get(uri) : client.get(uri))
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      throw Exception('Weather request failed (${res.statusCode})');
    }
    final body = jsonDecode(res.body);
    final current = body['current'];
    final daily = body['daily'] as Map<String, dynamic>;
    final times = (daily['time'] as List).cast<String>();
    final highs = daily['temperature_2m_max'] as List;
    final lows = daily['temperature_2m_min'] as List;
    final rain = daily['precipitation_probability_max'] as List;
    final codes = daily['weather_code'] as List;
    final forecast = List.generate(times.length, (index) {
      return DailyForecast(
        DateTime.parse(times[index]),
        (highs[index] as num).toDouble(),
        (lows[index] as num).toDouble(),
        (rain[index] as num?)?.toDouble() ?? 0,
        (codes[index] as num).toInt(),
      );
    });
    final t = (current['temperature_2m'] as num).toDouble();
    final rh = (current['relative_humidity_2m'] as num).toDouble();
    return WeatherData(
      t,
      rh,
      computeHeatIndexC(t, rh),
      forecast,
      DateTime.now(),
      locationLabel,
      (current['weather_code'] as num?)?.toInt(),
      (current['wind_speed_10m'] as num?)?.toDouble(),
    );
  }

  static String conditionName(int? code) {
    if (code == null) return 'Condition unavailable';
    if (code == 0) return 'Clear';
    if (code <= 3) return 'Partly cloudy';
    if (code == 45 || code == 48) return 'Fog';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code >= 61 && code <= 67) return 'Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Rain showers';
    if (code == 85 || code == 86) return 'Snow showers';
    if (code >= 95) return 'Thunderstorms';
    return 'Cloudy';
  }

  static WeatherData _withLocationLabel(
    WeatherData weather,
    String locationLabel,
  ) {
    return WeatherData(
      weather.tempC,
      weather.humidity,
      weather.heatIndexC,
      weather.forecast,
      weather.updatedAt,
      locationLabel,
      weather.weatherCode,
      weather.windSpeedKmh,
    );
  }

  @visibleForTesting
  static void clearCache() {
    _cache.clear();
    _inFlight.clear();
  }
}

class _WeatherCacheEntry {
  const _WeatherCacheEntry(this.weather, this.fetchedAt);

  final WeatherData weather;
  final DateTime fetchedAt;
}
