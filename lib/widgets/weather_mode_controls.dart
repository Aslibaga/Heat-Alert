import 'package:flutter/material.dart';

import '../services/heat_notification_service.dart';
import '../services/simulation_mode_service.dart';

/// Compact mode controls shared by the Home and Weather screens.
class WeatherModeControls extends StatelessWidget {
  const WeatherModeControls({super.key, this.onLiveModeSelected});

  final VoidCallback? onLiveModeSelected;

  Future<void> _openSimulationControls(BuildContext context) async {
    final controller = SimulationModeService.instance;
    final messenger = ScaffoldMessenger.of(context);
    final current = controller.simulatedWeather;
    double temperature = current?.tempC ?? 35;
    double humidity = current?.humidity ?? 60;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  20 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.science_outlined),
                        const SizedBox(width: 8),
                        Text(
                          'Simulation Mode',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Adjust the weather values, then apply them to the existing Heat Alert dashboard.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Temperature',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${temperature.toStringAsFixed(1)}°C',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: temperature,
                      min: -10,
                      max: 60,
                      divisions: 140,
                      label: '${temperature.toStringAsFixed(1)}°C',
                      onChanged: (value) {
                        setSheetState(() => temperature = value);
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '-10°C',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          '60°C',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Relative Humidity',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${humidity.round()}%',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: humidity,
                      min: 0,
                      max: 100,
                      divisions: 100,
                      label: '${humidity.round()}%',
                      onChanged: (value) {
                        setSheetState(() => humidity = value);
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '0%',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          '100%',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          controller.applySimulation(
                            temperatureC: temperature,
                            humidity: humidity,
                          );
                          Navigator.pop(sheetContext);
                          final shown =
                              await HeatNotificationService.showSimulatedNotification(
                                controller.simulatedWeather!,
                              );
                          if (!shown) {
                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'No simulated notification sent (not hazardous, or notification permission is off).',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Apply Simulation'),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        child: const Text('Cancel'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: SimulationModeService.instance,
      builder: (context, _) {
        final isSimulation = SimulationModeService.instance.isSimulationMode;
        final color = isSimulation
            ? const Color(0xFFB45309)
            : const Color(0xFF15803D);

        return Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isSimulation
                          ? Icons.science_outlined
                          : Icons.cloud_done_outlined,
                      color: color,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isSimulation ? 'SIMULATED DATA' : 'LIVE DATA',
                            style: TextStyle(
                              color: color,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                            ),
                          ),
                          Text(
                            isSimulation
                                ? 'Using your test temperature and humidity'
                                : 'Using current weather from Open-Meteo',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (isSimulation)
                      TextButton(
                        onPressed: () {
                          SimulationModeService.instance.useLiveMode();
                          onLiveModeSelected?.call();
                        },
                        child: const Text('Live Mode'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _openSimulationControls(context),
                    icon: const Icon(Icons.tune_rounded),
                    label: Text(
                      isSimulation
                          ? 'Adjust Simulation'
                          : 'Try Simulation Mode',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
