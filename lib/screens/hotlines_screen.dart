import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';
import '../widgets/main_navigation.dart';

class Hotline {
  final String name;
  final String number;
  final IconData icon;
  final Color color;

  const Hotline(this.name, this.number, this.icon, this.color);
}

class HotlinesScreen extends StatelessWidget {
  const HotlinesScreen({super.key});

  static const List<Hotline> hotlines = [
    Hotline(
      'National Emergency Hotline',
      '911',
      Icons.emergency,
      AppColors.emergencyRed,
    ),
    Hotline(
      'Philippine Red Cross',
      '143',
      Icons.local_hospital,
      AppColors.emergencyRed,
    ),
    Hotline('MDRRMO', '0909-341-0636', Icons.shield, AppColors.primary),
    Hotline('Ambulance', '911', Icons.medical_services, AppColors.emergencyRed),
    Hotline(
      'Police Station',
      '0998-589-5758',
      Icons.local_police,
      AppColors.primary,
    ),
    Hotline(
      'Fire Station (BFP)',
      '0930-327-1448',
      Icons.fire_truck,
      AppColors.emergencyRed,
    ),
  ];

  Future<void> _call(BuildContext context, String number) async {
    if (number.isEmpty) {
      _showMessage(context, 'Number not set yet');
      return;
    }
    try {
      final ok = await launchUrl(Uri(scheme: 'tel', path: number));
      if (!ok && context.mounted) {
        _showMessage(context, 'Could not open the dialer');
      }
    } catch (_) {
      if (context.mounted) {
        _showMessage(context, 'Calling is not supported on this device');
      }
    }
  }

  void _showMessage(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return HeatScreen(
      title: 'Emergency Hotlines',
      subtitle: 'Immediate help and local responders',
      bottomNavigationBar: const MainNavigationBar(
        currentTab: MainTab.emergency,
      ),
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
                AppColors.emergencyRed.withValues(alpha: 0.10),
                Colors.white.withValues(alpha: 0.06),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const IconBadge(
                        icon: Icons.emergency_share_rounded,
                        color: AppColors.emergencyRed,
                        size: 48,
                        radius: 15,
                        iconSize: 25,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'In an emergency',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Call 911 for immediate danger, injury, or fire.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.emergencyRed,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _call(context, '911'),
                      icon: const Icon(Icons.call_rounded),
                      label: const Text('Call 911 now'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(
            title: 'Emergency contacts',
            subtitle: 'Tap a contact to open your dialer',
            icon: Icons.contact_phone_outlined,
          ),
          ...hotlines.map(
            (h) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: GlassSurface(
                borderRadius: BorderRadius.circular(17),
                blurSigma: 10,
                child: InkWell(
                  borderRadius: BorderRadius.circular(17),
                  onTap: () => _call(context, h.number),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(13, 11, 11, 11),
                    child: Row(
                      children: [
                        IconBadge(
                          icon: h.icon,
                          color: h.color,
                          size: 44,
                          radius: 13,
                          iconSize: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                h.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                h.number.isEmpty ? 'Add number' : h.number,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: 'Call ${h.name}',
                          onPressed: () => _call(context, h.number),
                          style: IconButton.styleFrom(
                            backgroundColor: h.color.withValues(alpha: 0.12),
                            foregroundColor: h.color,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.call_rounded, size: 20),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          InfoBanner(
            icon: Icons.tips_and_updates_outlined,
            title: 'When you call',
            message: 'Stay calm, say your exact location, describe the emergency, and follow the dispatcher instructions. Keep the line open until they tell you to hang up.',
            color: AppColors.secondary,
          ),
        ],
      ),
    );
  }
}
