import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';
import 'checklist_screen.dart';
import 'crops_screen.dart';
import 'dry_spell_screen.dart';
import 'heat_illness_screen.dart';
import 'map_screen.dart';
import 'news_screen.dart';
import 'readiness_screen.dart';
import 'what_is_elnino_screen.dart';

class GuidesPage extends StatelessWidget {
  const GuidesPage({super.key});

  static const List<GuideCardData> _items = [
    GuideCardData(
      'Rain & Dry Days',
      'Monitor days without rain and drought risk',
      Icons.water_drop_outlined,
      AppColors.secondary,
      DrySpellScreen.new,
      'Emergency priority',
    ),
    GuideCardData(
      'Heat First Aid',
      'Recognize heat illness and know what to do',
      Icons.health_and_safety,
      AppColors.primary,
      HeatIllnessScreen.new,
      'Emergency priority',
    ),
    GuideCardData(
      'Help Map',
      'Find hospitals and shelters near you',
      Icons.location_on,
      AppColors.secondary,
      MapScreen.new,
      'Emergency priority',
    ),
    GuideCardData(
      'Am I Prepared?',
      'Check your household readiness',
      Icons.fact_check,
      AppColors.primary,
      ReadinessScreen.new,
      'Essential preparation',
    ),
    GuideCardData(
      'My Checklist',
      'Track your preparation tasks',
      Icons.task_alt,
      AppColors.secondary,
      ChecklistScreen.new,
      'Essential preparation',
    ),
    GuideCardData(
      'News & Videos',
      'Read and watch the latest El Niño updates',
      Icons.play_circle_fill,
      AppColors.primary,
      NewsScreen.new,
      'Helpful information',
    ),
    GuideCardData(
      'How to Plant',
      'Learn dry-season planting and crop tips',
      Icons.agriculture,
      AppColors.secondary,
      CropsScreen.new,
      'Helpful information',
    ),
    GuideCardData(
      'What is El Niño?',
      'Understand El Niño facts and common myths',
      Icons.public,
      AppColors.primary,
      WhatIsElNinoScreen.new,
      'General information',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return HeatScreen(
      title: 'Quick Guides',
      subtitle: 'Heat, rain, health, and preparedness tools',
      centerContent: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          GlassSurface(
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.all(17),
              child: Row(
                children: [
                  const IconBadge(
                    icon: Icons.auto_stories_rounded,
                    color: AppColors.primary,
                    size: 46,
                    radius: 14,
                    iconSize: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Everything in one place',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Open a guide for practical, step-by-step help.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ..._items.map((item) => GuideCard(item: item)),
        ],
      ),
    );
  }
}

class GuideCardData {
  final String title;
  final String description;
  final IconData icon;
  final Color foreground;
  final Widget Function() page;
  final String priority;

  const GuideCardData(
    this.title,
    this.description,
    this.icon,
    this.foreground,
    this.page,
    this.priority,
  );
}

class GuideCard extends StatelessWidget {
  final GuideCardData item;

  const GuideCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: GlassSurface(
        borderRadius: BorderRadius.circular(18),
        blurSigma: 10,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => item.page()),
          ),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconBadge(
                  icon: item.icon,
                  color: item.foreground,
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
                        item.title,
                        maxLines: null,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description,
                        maxLines: null,
                        style: theme.textTheme.bodySmall?.copyWith(
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.priority.toUpperCase(),
                        maxLines: null,
                        style: TextStyle(
                          fontSize: 9.5,
                          letterSpacing: 0.4,
                          fontWeight: FontWeight.w900,
                          color: theme.brightness == Brightness.dark
                              ? theme.colorScheme.secondary
                              : item.foreground,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
