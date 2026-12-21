import 'dart:math';

import 'package:flutter/material.dart';

import '../services/location_service.dart';
import '../services/rainfall_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';

class DrySpellScreen extends StatefulWidget {
  const DrySpellScreen({super.key});

  @override
  State<DrySpellScreen> createState() => _DrySpellScreenState();
}

class _DrySpellScreenState extends State<DrySpellScreen> {
  late Future<DrySpellData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<DrySpellData> _load() async {
    final pos = await LocationService.getPosition();
    return RainfallService.fetch(pos.latitude, pos.longitude);
  }

  void _refresh() {
    setState(() {
      _future = _load();
    });
  }

  Color _riskColor(String risk) {
    switch (risk) {
      case 'High':
        return AppColors.emergencyRed;
      case 'Moderate':
        return const Color(0xFFB7791F);
      default:
        return AppColors.safetyGreen;
    }
  }

  String _advice(String risk) {
    switch (risk) {
      case 'High':
        return 'A long dry stretch. Prioritize drinking and cooking water, locate your backup water source, and open the Conserve Water guide.';
      case 'Moderate':
        return 'Dry days are adding up. Start conserving water and check how much you have stored.';
      default:
        return 'Rain has fallen recently. Keep your containers ready and keep following the forecast.';
    }
  }

  String _fmt(DateTime d) {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${m[d.month - 1]} ${d.day}';
  }

  Widget _buildChart(List<DailyRain> days) {
    final start = days.length > 21 ? days.length - 21 : 0;
    final shown = days.sublist(start);
    final maxMm = shown.fold<double>(1.0, (m, d) => max(m, d.mm));
    final theme = Theme.of(context);

    return GlassSurface(
      borderRadius: BorderRadius.circular(20),
      blurSigma: 10,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rainfall overview',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 3),
            Text(
              'Recent rain and the next 7-day outlook',
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: shown.map((d) {
                  final h = (d.mm / maxMm * 110).clamp(3.0, 110.0).toDouble();
                  return Expanded(
                    child: Tooltip(
                      message: '${_fmt(d.date)}: ${d.mm.toStringAsFixed(1)} mm',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1.5),
                        child: Container(
                          height: h,
                          decoration: BoxDecoration(
                            color: d.isForecast
                                ? const Color(0xFF7DD3FC)
                                : const Color(0xFF2563EB),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            const Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _ChartLegend(color: Color(0xFF2563EB), label: 'Past rainfall'),
                _ChartLegend(
                  color: Color(0xFF7DD3FC),
                  label: 'Predicted rainfall',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryTile({
    required IconData icon,
    required String label,
    required String value,
    required String detail,
    required Color color,
  }) {
    final theme = Theme.of(context);
    return GlassSurface(
      borderRadius: BorderRadius.circular(17),
      blurSigma: 8,
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBadge(
              icon: icon,
              color: color,
              size: 34,
              radius: 10,
              iconSize: 18,
            ),
            const SizedBox(height: 9),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                height: 1.1,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              detail,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 9.5),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return HeatScreen(
      title: 'Rain & Dry Days',
      subtitle: 'Rainfall outlook and water risk',
      actions: [
        IconButton(
          tooltip: 'Refresh rainfall data',
          icon: const Icon(Icons.refresh_rounded),
          onPressed: _refresh,
        ),
      ],
      centerContent: true,
      child: FutureBuilder<DrySpellData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const HeatLoading(message: 'Checking local rainfall');
          }
          if (snapshot.hasError) {
            return _errorState(snapshot.error);
          }

          final d = snapshot.data!;
          final color = _riskColor(d.risk);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              GlassSurface(
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconBadge(
                            icon: d.risk == 'Low'
                                ? Icons.water_drop_outlined
                                : Icons.warning_amber_rounded,
                            color: color,
                            size: 44,
                            radius: 13,
                            iconSize: 23,
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Text(
                              'WATER-RISK OUTLOOK',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.6,
                                color: color,
                              ),
                            ),
                          ),
                          RiskPill(
                            label: '${d.risk} risk',
                            color: color,
                            compact: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${d.dryStreak}',
                        style: TextStyle(
                          fontSize: 58,
                          height: 1,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -2,
                          color: color,
                        ),
                      ),
                      const Text(
                        'dry days in a row',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _advice(d.risk),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 13),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 9,
                crossAxisSpacing: 9,
                mainAxisExtent: 164,
                children: [
                  _summaryTile(
                    icon: Icons.history_rounded,
                    label: 'Last 30 days',
                    value: '${d.past30Mm.toStringAsFixed(1)} mm',
                    detail: 'Total rainfall recorded',
                    color: const Color(0xFF2563EB),
                  ),
                  _summaryTile(
                    icon: Icons.calendar_today_rounded,
                    label: 'Next 7 days',
                    value: '${d.next7Mm.toStringAsFixed(1)} mm',
                    detail: 'Predicted rainfall',
                    color: const Color(0xFF0284C7),
                  ),
                  _summaryTile(
                    icon: Icons.umbrella_rounded,
                    label: 'Next rain',
                    value: d.nextRain == null
                        ? 'No rain predicted'
                        : _fmt(d.nextRain!),
                    detail: 'Based on the 7-day forecast',
                    color: const Color(0xFF0891B2),
                  ),
                  _summaryTile(
                    icon: Icons.lightbulb_outline_rounded,
                    label: 'What to do',
                    value: d.risk == 'Low' ? 'Stay prepared' : 'Save water',
                    detail: d.risk == 'Low'
                        ? 'Keep checking rainfall'
                        : 'Reduce non-essential use',
                    color: AppColors.primary,
                  ),
                ],
              ),
              const SizedBox(height: 13),
              _buildChart(d.days),
              const SizedBox(height: 13),
              InfoBanner(
                icon: Icons.info_outline_rounded,
                title: 'How this is estimated',
                message: 'Less than 1 mm of rainfall counts as a dry day. High water-risk levels are estimates based on dry days in a row—not an official PAGASA drought warning. Rainfall comes from weather model data and may differ from local rain gauges.',
                color: const Color(0xFF2563EB),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _errorState(Object? error) {
    return HeatMessage(
      icon: Icons.cloud_off_rounded,
      title: 'Rainfall is unavailable',
      message: error is LocationAccessException
          ? '${error.message}\n\nTurn on location and internet access, then try again.'
          : 'Turn on location and internet access, then try again.',
      action: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          if (error is LocationAccessException &&
              (error.permanentlyDenied || error.locationServicesDisabled))
            OutlinedButton.icon(
              onPressed: () async {
                final opened = error.permanentlyDenied
                    ? await LocationService.openAppSettings()
                    : error.locationServicesDisabled
                    ? await LocationService.openSettings()
                    : false;
                if (!opened) _refresh();
              },
              icon: const Icon(Icons.settings_outlined),
              label: const Text('Location settings'),
            ),
          FilledButton.icon(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  final Color color;
  final String label;

  const _ChartLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
