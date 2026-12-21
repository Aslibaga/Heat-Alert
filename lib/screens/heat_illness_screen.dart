import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/heat_illness_data.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';
import 'hotlines_screen.dart';

class HeatIllnessScreen extends StatelessWidget {
  const HeatIllnessScreen({super.key});

  Future<void> _call911(BuildContext context) async {
    try {
      final ok = await launchUrl(Uri(scheme: 'tel', path: '911'));
      if (!ok && context.mounted) {
        _message(context, 'Calling works on a phone. Dial 911 on your phone.');
      }
    } catch (_) {
      if (context.mounted) {
        _message(context, 'Calling works on a phone. Dial 911 on your phone.');
      }
    }
  }

  void _message(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _label(String text, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 19, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 11,
                letterSpacing: 0.5,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bullets(BuildContext context, List<String> items) {
    final theme = Theme.of(context);
    return Column(
      children: items
          .map(
            (t) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurfaceVariant,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      t,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _numbered(BuildContext context, List<String> items, Color color) {
    final theme = Theme.of(context);
    return Column(
      children: items.asMap().entries.map((e) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${e.key + 1}',
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  e.value,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _levelCard(BuildContext context, HeatLevel l, {bool open = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: GlassSurface(
        borderRadius: BorderRadius.circular(18),
        blurSigma: 10,
        child: Theme(
          data: theme.copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: open,
            shape: const Border(),
            collapsedShape: const Border(),
            tilePadding: const EdgeInsets.symmetric(horizontal: 14),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            leading: IconBadge(
              icon: l.icon,
              color: l.color,
              size: 40,
              radius: 12,
              iconSize: 21,
            ),
            title: Text(
              l.name,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            subtitle: Text(
              l.severity,
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
            ),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.summary,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
              ),
              _label('Signs', Icons.visibility_outlined, l.color),
              _bullets(context, l.signs),
              _label('What to do', Icons.healing_outlined, l.color),
              _numbered(context, l.steps, l.color),
              _label(
                'Get medical help if',
                Icons.local_hospital_outlined,
                l.color,
              ),
              _bullets(context, l.getHelp),
            ],
          ),
        ),
      ),
    );
  }

  Widget _listCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    List<String> items,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassSurface(
        borderRadius: BorderRadius.circular(18),
        blurSigma: 10,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconBadge(
                    icon: icon,
                    color: color,
                    size: 36,
                    radius: 11,
                    iconSize: 19,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _bullets(context, items),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return HeatScreen(
      title: 'Heat First Aid',
      subtitle: 'Know the signs and act quickly',
      centerContent: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          GlassSurface(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.emergencyRed.withValues(alpha: 0.12),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const IconBadge(
                        icon: Icons.emergency_rounded,
                        color: AppColors.emergencyRed,
                        size: 44,
                        radius: 13,
                        iconSize: 23,
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          'Heatstroke is an emergency',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.emergencyRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Text(
                    'If someone is confused, faints, has a seizure, or has very hot skin, call emergency services right away. Do not wait for them to get better on their own.',
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.emergencyRed,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => _call911(context),
                          icon: const Icon(Icons.call_rounded, size: 18),
                          label: const Text('Call 911'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HotlinesScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.phone_in_talk, size: 18),
                          label: const Text('Hotlines'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(
            title: 'Know the three levels',
            subtitle: 'Tap a level to see signs and what to do',
            icon: Icons.thermostat_rounded,
          ),
          ...heatLevels.asMap().entries.map(
            (e) => _levelCard(
              context,
              e.value,
              open: e.key == heatLevels.length - 1,
            ),
          ),
          const SizedBox(height: 4),
          _listCard(
            context,
            'Who is at higher risk',
            Icons.groups_rounded,
            const Color(0xFF6B4CA8),
            heatRiskGroups,
          ),
          _listCard(
            context,
            'How to prevent it',
            Icons.shield_outlined,
            AppColors.safetyGreen,
            heatPrevention,
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              'This is general first aid information based on guidance from the US CDC and National Weather Service. It is not a diagnosis and does not replace medical care. When in doubt, get medical help.',
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
