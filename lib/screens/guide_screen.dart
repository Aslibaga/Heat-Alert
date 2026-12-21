import 'package:flutter/material.dart';

import '../data/guides_data.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';

class GuideScreen extends StatelessWidget {
  final Guide guide;

  const GuideScreen({super.key, required this.guide});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final accent = guide.color;

    return HeatScreen(
      title: guide.title,
      subtitle: 'Quick guide',
      centerContent: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          GlassSurface(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accent.withValues(alpha: 0.14),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(17),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconBadge(
                    icon: guide.icon,
                    color: accent,
                    size: 52,
                    radius: 16,
                    iconSize: 27,
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          guide.title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                            fontSize: 19,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          guide.introduction,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: muted,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final section in guide.sections) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(3, 0, 3, 8),
              child: Text(
                section.heading,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
            GlassSurface(
              borderRadius: BorderRadius.circular(18),
              blurSigma: 10,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 6),
                child: Column(
                  children: [
                    for (
                      var index = 0;
                      index < section.points.length;
                      index++
                    ) ...[
                      if (index > 0) const SoftDivider(),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Text(
                                section.points[index],
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          InfoBanner(
            icon: Icons.info_outline_rounded,
            title: 'Important reminder',
            message: guide.reminder,
            color: accent,
          ),
        ],
      ),
    );
  }
}
