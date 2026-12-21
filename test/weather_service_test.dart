import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:elnino_prep/services/weather_service.dart';

void main() {
  setUp(WeatherService.clearCache);
  tearDown(WeatherService.clearCache);

  test(
    'parses current weather, wind, condition, and forecast data once',
    () async {
      var requests = 0;
      final client = MockClient((request) async {
        requests++;
        expect(
          request.url.queryParameters['current'],
          contains('weather_code'),
        );
        expect(
          request.url.queryParameters['current'],
          contains('wind_speed_10m'),
        );
        return http.Response(
          jsonEncode({
            'current': {
              'temperature_2m': 32,
              'relative_humidity_2m': 60,
              'weather_code': 61,
              'wind_speed_10m': 12.5,
            },
            'daily': {
              'time': ['2026-12-21'],
              'temperature_2m_max': [34],
              'temperature_2m_min': [25],
              'precipitation_probability_max': [65],
              'weather_code': [63],
            },
          }),
          200,
        );
      });
      addTearDown(client.close);

      final readings = await Future.wait([
        WeatherService.fetch(
          14.6,
          121.0,
          client: client,
          locationLabel: 'Sample Municipality',
        ),
        WeatherService.fetch(
          14.6,
          121.0,
          client: client,
          locationLabel: 'Sample Municipality',
        ),
      ]);

      expect(requests, 1);
      expect(readings.first.tempC, 32);
      expect(readings.first.humidity, 60);
      expect(readings.first.weatherCode, 61);
      expect(readings.first.windSpeedKmh, 12.5);
      expect(readings.first.locationLabel, 'Sample Municipality');
      expect(readings.first.forecast.single.weatherCode, 63);
      expect(readings.first.forecast.single.precipitationChance, 65);
      expect(WeatherService.conditionName(readings.first.weatherCode), 'Rain');
      expect(WeatherData(35, 60, 42).level, 'Danger');

      await WeatherService.fetch(14.6, 121.0, client: client);
      expect(requests, 1);

      await WeatherService.fetch(
        14.6,
        121.0,
        client: client,
        forceRefresh: true,
      );
      expect(requests, 2);
    },
  );

  test('heat index equals air temperature below formula threshold', () {
    expect(WeatherService.usesAirTemperatureFallback(10.5), isTrue);
    expect(WeatherService.computeHeatIndexC(10.5, 65), 10.5);
    final coolReading = WeatherData(10.5, 65, 10.5);
    expect(coolReading.level, 'Not Hazardous');
    expect(coolReading.heatIndexUsesAirTemperatureFallback, isTrue);
  });
}
