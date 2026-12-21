import 'package:flutter_test/flutter_test.dart';

import 'package:elnino_prep/services/heat_index_service.dart';
import 'package:elnino_prep/services/weather_service.dart';
import 'package:elnino_prep/theme/app_theme.dart';

void main() {
  test('PAGASA heat index boundaries', () {
    expect(HeatIndexService.classify(26), HeatIndexCategory.notHazardous);
    expect(HeatIndexService.classify(27), HeatIndexCategory.caution);
    expect(HeatIndexService.classify(32), HeatIndexCategory.caution);
    expect(HeatIndexService.classify(33), HeatIndexCategory.extremeCaution);
    expect(HeatIndexService.classify(41), HeatIndexCategory.extremeCaution);
    expect(HeatIndexService.classify(42), HeatIndexCategory.danger);
    expect(HeatIndexService.classify(51), HeatIndexCategory.danger);
    expect(HeatIndexService.classify(52), HeatIndexCategory.extremeDanger);
    expect(HeatIndexService.classify(55), HeatIndexCategory.extremeDanger);
  });

  test('severity colors use the centralized status palette', () {
    expect(
      HeatIndexService.color(HeatIndexCategory.notHazardous),
      AppColors.safetyGreen,
    );
    expect(
      HeatIndexService.color(HeatIndexCategory.caution),
      AppColors.warningAmber,
    );
    expect(
      HeatIndexService.color(HeatIndexCategory.extremeCaution),
      AppColors.secondary,
    );
    expect(
      HeatIndexService.color(HeatIndexCategory.danger),
      AppColors.emergencyRed,
    );
    expect(
      HeatIndexService.color(HeatIndexCategory.extremeDanger),
      AppColors.emergencyRed,
    );
  });

  test('WeatherData labels use the same classification boundaries', () {
    expect(
      HeatIndexService.name(HeatIndexCategory.notHazardous).toUpperCase(),
      'NOT HAZARDOUS',
    );
    expect(WeatherData(30, 50, 27).level, 'Caution');
    expect(WeatherData(35, 50, 33).level, 'Extreme Caution');
    expect(WeatherData(40, 50, 42).level, 'Danger');
    expect(WeatherData(45, 50, 52).level, 'Extreme Danger');
  });
}
