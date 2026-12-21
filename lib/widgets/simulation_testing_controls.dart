import 'package:flutter/material.dart';

import '../services/simulation_mode_service.dart';
import 'glass_surface.dart';

/// Simulation inputs used only by the Simulation Testing page.
class SimulationTestingControls extends StatelessWidget {
  const SimulationTestingControls({super.key});

  Future<void> _openSimulationControls(BuildContext context) async {
    final controller = SimulationModeService.instance;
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
                          'Test Readings',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'These values are test-only and never change live weather readings.',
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
                        },
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Apply Test Readings'),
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
        final color = Theme.of(context).colorScheme.primary;

        return GlassSurface(
          borderRadius: BorderRadius.circular(18),
          blurSigma: 10,
          child: Column(
            children: [
              Container(height: 4, color: color),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            isSimulation
                                ? Icons.science_outlined
                                : Icons.cloud_done_outlined,
                            color: color,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'SIMULATION TESTING',
                                style: TextStyle(
                                  color: color,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              Text(
                                isSimulation
                                    ? 'Test readings are active on this page only'
                                    : 'Live weather screens remain unchanged',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (isSimulation)
                          TextButton(
                            onPressed:
                                SimulationModeService.instance.useLiveMode,
                            child: const Text('Reset'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _openSimulationControls(context),
                        icon: const Icon(Icons.tune_rounded),
                        label: Text(
                          isSimulation
                              ? 'Adjust Test Readings'
                              : 'Set Test Readings',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
