import 'package:flutter_test/flutter_test.dart';
import 'package:elnino_prep/services/heat_index_service.dart';
import 'package:elnino_prep/services/simulation_mode_service.dart';
import 'package:elnino_prep/services/weather_service.dart';

void main() {
  final simulation = SimulationModeService.instance;

  setUp(() {
    simulation.useLiveMode();
  });

  test('applies simulated readings using the existing heat index formula', () {
    simulation.applySimulation(temperatureC: 40, humidity: 70);

    final result = simulation.simulatedWeather;
    expect(simulation.isSimulationMode, isTrue);
    expect(result, isNotNull);
    expect(result!.tempC, 40);
    expect(result.humidity, 70);
    expect(result.heatIndexC, WeatherService.computeHeatIndexC(40, 70));
    expect(result.locationLabel, 'Simulated conditions');
    expect(
      HeatIndexService.classify(result.heatIndexC),
      HeatIndexCategory.extremeDanger,
    );
  });

  test('returns to live mode and clears simulated readings', () {
    simulation.applySimulation(temperatureC: 40, humidity: 70);
    simulation.useLiveMode();

    expect(simulation.isSimulationMode, isFalse);
    expect(simulation.simulatedWeather, isNull);
  });

  test('rejects temperature outside the supported simulation range', () {
    expect(
      () => simulation.applySimulation(temperatureC: 61, humidity: 50),
      throwsArgumentError,
    );
  });

  test('rejects humidity outside the valid percentage range', () {
    expect(
      () => simulation.applySimulation(temperatureC: 35, humidity: 101),
      throwsArgumentError,
    );
  });

  test('provides formula-based test profiles for every severity category', () {
    for (final category in HeatIndexCategory.values) {
      final sample = SimulationModeService.sampleForCategory(category);
      expect(
        sample.heatIndexC,
        WeatherService.computeHeatIndexC(sample.tempC, sample.humidity),
      );
      expect(HeatIndexService.classify(sample.heatIndexC), category);
      expect(sample.locationLabel, 'TEST scenario');
    }
  });
}
