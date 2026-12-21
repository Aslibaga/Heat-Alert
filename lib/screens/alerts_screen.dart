import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';
import '../widgets/main_navigation.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final alerts = [
      (
        Icons.water_drop_outlined,
        'Dry conditions',
        'Use water carefully and check local rainfall updates regularly.',
        'Weather guidance',
        AppColors.secondary,
      ),
      (
        Icons.wb_sunny_rounded,
        'Heat safety',
        'Limit time outdoors during peak heat and watch for signs of heat illness.',
        'Health reminder',
        AppColors.warningAmber,
      ),
      (
        Icons.info_outline_rounded,
        'Official warnings',
        'Follow announcements from PAGASA and your local government.',
        'Important notice',
        AppColors.emergencyRed,
      ),
    ];

    return HeatScreen(
      title: 'Alerts',
      subtitle: 'Preparation reminders and official guidance',
      bottomNavigationBar: const MainNavigationBar(currentTab: MainTab.alerts),
      centerContent: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          GlassSurface(
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const IconBadge(
                    icon: Icons.notifications_active_outlined,
                    color: AppColors.primary,
                    size: 46,
                    radius: 14,
                    iconSize: 23,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Stay ahead of the heat',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'This page shows important preparation reminders. Official evacuations and severe-weather orders should always come from authorized agencies.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(
            title: 'Active reminders',
            icon: Icons.campaign_outlined,
          ),
          ...alerts.map(
            (alert) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassSurface(
                borderRadius: BorderRadius.circular(18),
                blurSigma: 10,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconBadge(
                        icon: alert.$1,
                        color: alert.$5,
                        size: 42,
                        radius: 12,
                        iconSize: 21,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alert.$4.toUpperCase(),
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                                color: alert.$5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              alert.$2,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              alert.$3,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(height: 1.4),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          InfoBanner(
            icon: Icons.verified_outlined,
            title: 'Official sources first',
            message: 'For live warnings, check PAGASA and your local disaster risk reduction office. This app supports preparation but does not replace official orders.',
            color: AppColors.safetyGreen,
          ),
        ],
      ),
    );
  }
}
