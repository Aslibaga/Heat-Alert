import 'package:flutter/material.dart';

import '../services/heat_emergency_alert_service.dart';
import '../services/heat_index_service.dart';
import '../services/heat_notification_service.dart';
import '../services/simulation_mode_service.dart';
import '../services/weather_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';
import '../widgets/simulation_testing_controls.dart';

class SimulationTestingScreen extends StatelessWidget {
  const SimulationTestingScreen({super.key});

  void _selectScenario(HeatIndexCategory category) {
    final sample = SimulationModeService.sampleForCategory(category);
    SimulationModeService.instance.applySimulation(
      temperatureC: sample.tempC,
      humidity: sample.humidity,
    );
  }

  Future<bool> _sendTestNotification(WeatherData weather) {
    return HeatNotificationService.showSimulatedNotification(weather);
  }

  Future<bool> _showTestPopup(WeatherData weather) async {
    final category = HeatIndexService.classify(weather.heatIndexC);
    if (category.index < HeatIndexCategory.danger.index) return false;
    final alert = await HeatEmergencyAlertService.instance.showTestAlert(
      weather,
    );
    return alert != null;
  }

  void _showResult(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _testPopup(BuildContext context, WeatherData? weather) async {
    if (weather == null) return;
    final category = HeatIndexService.classify(weather.heatIndexC);
    if (category.index < HeatIndexCategory.danger.index) {
      _showResult(
        context,
        'Use a Danger or Extreme Danger test reading to display the emergency popup.',
      );
      return;
    }

    final shown = await _showTestPopup(weather);
    if (!context.mounted) return;
    if (!shown) {
      _showResult(
        context,
        'Test popup suppressed to protect an active real emergency alert.',
      );
    }
  }

  Future<void> _testNotification(
    BuildContext context,
    WeatherData? weather,
  ) async {
    if (weather == null) return;
    final shown = await _sendTestNotification(weather);
    if (!context.mounted) return;
    _showResult(
      context,
      shown
          ? '[TEST ALERT] Android notification sent. No in-app popup was opened.'
          : 'Test notification was not sent. Check notification permission.',
    );
  }

  Future<void> _testBoth(BuildContext context, WeatherData? weather) async {
    if (weather == null) return;
    final notificationShown = await _sendTestNotification(weather);
    if (!context.mounted) return;
    final popupShown = await _showTestPopup(weather);
    if (!context.mounted) return;
    final popupSuppressed =
        HeatIndexService.classify(weather.heatIndexC).index >=
            HeatIndexCategory.danger.index &&
        !popupShown;
    final popupMessage = popupShown
        ? 'centered test popup shown'
        : popupSuppressed
        ? 'popup suppressed to protect an active real alert'
        : 'popup requires Danger or Extreme Danger';
    _showResult(
      context,
      '[TEST ALERT] ${notificationShown ? 'Android notification sent' : 'notification not sent (check permission)'}; $popupMessage.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return HeatScreen(
      title: 'Simulation Testing',
      subtitle: 'Test-only controls. Live data is never changed.',
      centerContent: true,
      child: AnimatedBuilder(
        animation: SimulationModeService.instance,
        builder: (context, _) {
          final weather = SimulationModeService.instance.simulatedWeather;
          final category = weather == null
              ? null
              : HeatIndexService.classify(weather.heatIndexC);
          final risk = category == null
              ? null
              : HeatRisk.fromCategory(category);
          final severityColor =
              risk?.color ?? theme.colorScheme.onSurfaceVariant;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              InfoBanner(
                icon: Icons.science_outlined,
                message: 'TESTING ONLY — readings and alerts on this page do not affect live weather, real emergency history, or production alert preferences.',
                color: AppColors.warningAmber,
              ),
              const SizedBox(height: 13),
              const SimulationTestingControls(),
              const SizedBox(height: 16),
              _sectionTitle(context, 'TEST SEVERITY LEVELS'),
              Text(
                'Choose a generated test profile. The displayed heat index is recalculated using the production formula and thresholds.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final level in HeatIndexCategory.values)
                    ActionChip(
                      avatar: Icon(
                        Icons.science_outlined,
                        size: 17,
                        color: HeatIndexService.color(level),
                      ),
                      label: Text(HeatIndexService.name(level)),
                      onPressed: () => _selectScenario(level),
                    ),
                ],
              ),
              const SizedBox(height: 15),
              GlassSurface(
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: weather == null
                      ? Text(
                          'Set test readings or choose a severity profile to begin.',
                          style: theme.textTheme.bodyMedium,
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'CURRENT TEST READING',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: severityColor,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                                if (risk != null)
                                  RiskPill(
                                    label: risk.label,
                                    color: risk.color,
                                    icon: risk.icon,
                                    compact: true,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${weather.heatIndexC.toStringAsFixed(1)}°C',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: severityColor,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${HeatIndexService.name(category!)} · Air ${weather.tempC.toStringAsFixed(1)}°C · Humidity ${weather.humidity.round()}%',
                            ),
                            const SizedBox(height: 8),
                            Text(
                              HeatIndexService.recommendation(category),
                              style: theme.textTheme.bodySmall?.copyWith(
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton.icon(
                    onPressed: weather == null
                        ? null
                        : () => _testNotification(context, weather),
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Test Android Notification'),
                  ),
                  const SizedBox(height: 7),
                  OutlinedButton.icon(
                    onPressed: weather == null
                        ? null
                        : () => _testPopup(context, weather),
                    icon: const Icon(Icons.warning_amber_rounded),
                    label: const Text('Test Emergency Popup'),
                  ),
                  const SizedBox(height: 7),
                  OutlinedButton.icon(
                    onPressed: weather == null
                        ? null
                        : () => _testBoth(context, weather),
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Test Both'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Popup-only tests do not send notifications. Notification-only tests do not open a popup unless you tap that notification. Test Both runs both actions. All test alerts use a separate channel and never enter real emergency history.',
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 0.4),
      ),
    );
  }
}
