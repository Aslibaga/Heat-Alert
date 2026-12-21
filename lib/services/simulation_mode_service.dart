import 'package:flutter/foundation.dart';

import 'heat_index_service.dart';
import 'weather_service.dart';

/// Holds in-memory test readings for the Simulation Testing page only.
class SimulationModeService extends ChangeNotifier {
  SimulationModeService._();

  static final SimulationModeService instance = SimulationModeService._();

  bool _isSimulationMode = false;
  WeatherData? _simulatedWeather;

  bool get isSimulationMode => _isSimulationMode;
  WeatherData? get simulatedWeather => _simulatedWeather;

  static WeatherData sampleForCategory(HeatIndexCategory category) {
    if (category == HeatIndexCategory.notHazardous) {
      const temperatureC = 25.0;
      const humidity = 50.0;
      return WeatherData(
        temperatureC,
        humidity,
        WeatherService.computeHeatIndexC(temperatureC, humidity),
        const [],
        DateTime.now(),
        'TEST scenario',
      );
    }

    for (var temperatureC = 27.0; temperatureC <= 60; temperatureC += 0.5) {
      for (var humidity = 0.0; humidity <= 100; humidity += 5) {
        final heatIndex = WeatherService.computeHeatIndexC(
          temperatureC,
          humidity,
        );
        if (HeatIndexService.classify(heatIndex) == category) {
          return WeatherData(
            temperatureC,
            humidity,
            heatIndex,
            const [],
            DateTime.now(),
            'TEST scenario',
          );
        }
      }
    }
    throw StateError('No valid test sample found for $category.');
  }

  void applySimulation({
    required double temperatureC,
    required double humidity,
  }) {
    if (!temperatureC.isFinite || temperatureC < -10 || temperatureC > 60) {
      throw ArgumentError.value(
        temperatureC,
        'temperatureC',
        'Temperature must be between -10°C and 60°C.',
      );
    }
    if (!humidity.isFinite || humidity < 0 || humidity > 100) {
      throw ArgumentError.value(
        humidity,
        'humidity',
        'Humidity must be between 0% and 100%.',
      );
    }

    final heatIndex = WeatherService.computeHeatIndexC(temperatureC, humidity);

    _simulatedWeather = WeatherData(
      temperatureC,
      humidity,
      heatIndex,
      const [],
      DateTime.now(),
      'Simulated conditions',
    );
    _isSimulationMode = true;
    notifyListeners();
  }

  void useLiveMode() {
    _isSimulationMode = false;
    _simulatedWeather = null;
    notifyListeners();
  }
}
