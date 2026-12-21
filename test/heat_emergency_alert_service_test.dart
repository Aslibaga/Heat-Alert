import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:elnino_prep/services/app_preferences.dart';
import 'package:elnino_prep/services/heat_emergency_alert_service.dart';
import 'package:elnino_prep/services/heat_index_service.dart';
import 'package:elnino_prep/services/weather_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'deduplicates unchanged alerts and records severity escalation',
    () async {
      SharedPreferences.setMockInitialValues({});
      await AppPreferences.instance.initialize();
      final service = HeatEmergencyAlertService.instance;
      await service.initialize();

      WeatherData reading(double heatIndex) =>
          WeatherData(35, 60, heatIndex, const [], DateTime(2026, 12, 21, 12));

      final first = await service.evaluate(reading(44), showPopup: false);
      final repeated = await service.evaluate(reading(45), showPopup: false);
      expect(first?.category, HeatIndexCategory.danger);
      expect(repeated?.id, first?.id);
      expect(service.history, hasLength(1));

      await service.acknowledge(first!.id);
      expect(service.history.first.acknowledged, isTrue);

      final escalation = await service.evaluate(reading(52), showPopup: false);
      expect(escalation?.category, HeatIndexCategory.extremeDanger);
      expect(escalation?.eventId, first.eventId);
      expect(escalation?.acknowledged, isFalse);
      expect(service.history, hasLength(2));

      await service.evaluate(reading(38), showPopup: false);
      final nextEvent = await service.evaluate(reading(44), showPopup: false);
      expect(nextEvent?.eventId, isNot(first.eventId));
      expect(service.history, hasLength(3));

      final historyLength = service.history.length;
      await service.showTestAlert(reading(54));
      expect(service.history, hasLength(historyLength));
    },
  );
}
