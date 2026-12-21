import 'package:flutter/material.dart';

import '../data/elnino_info_data.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';

class WhatIsElNinoScreen extends StatelessWidget {
  const WhatIsElNinoScreen({super.key});

  Widget _point(BuildContext context, String text) {
    final i = text.indexOf(': ');
    final hasLabel = i > 0 && i <= 40;
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(height: 1.45);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.7),
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: hasLabel
                ? Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: text.substring(0, i + 1),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        TextSpan(text: text.substring(i + 1)),
                      ],
                    ),
                    style: style,
                  )
                : Text(text, style: style),
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, InfoSection s, {bool open = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: GlassSurface(
        borderRadius: BorderRadius.circular(18),
        blurSigma: 10,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: open,
            shape: const Border(),
            collapsedShape: const Border(),
            tilePadding: const EdgeInsets.symmetric(horizontal: 14),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            leading: IconBadge(
              icon: s.icon,
              color: s.color,
              size: 38,
              radius: 11,
              iconSize: 20,
            ),
            title: Text(
              s.title,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14.5,
              ),
            ),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (s.intro.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    s.intro,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(height: 1.4),
                  ),
                ),
              ...s.points.map((point) => _point(context, point)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _claim(BuildContext context, Claim c) {
    final color = c.isFact ? AppColors.safetyGreen : AppColors.emergencyRed;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassSurface(
        borderRadius: BorderRadius.circular(18),
        blurSigma: 10,
        child: Theme(
          data: theme.copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            shape: const Border(),
            collapsedShape: const Border(),
            tilePadding: const EdgeInsets.symmetric(horizontal: 14),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            leading: IconBadge(
              icon: Icons.help_outline_rounded,
              color: theme.colorScheme.onSurfaceVariant,
              size: 36,
              radius: 11,
              iconSize: 19,
            ),
            title: Text(
              '"${c.statement}"',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
                height: 1.3,
              ),
            ),
            subtitle: Text(
              'Tap to see if it is a fact or a bluff',
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 10.5),
            ),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RiskPill(
                label: c.isFact ? 'FACT' : 'BLUFF',
                color: color,
                icon: c.isFact
                    ? Icons.check_circle_outline_rounded
                    : Icons.cancel_outlined,
                solid: true,
                compact: true,
              ),
              const SizedBox(height: 9),
              Text(
                c.explanation,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
              ),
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
      title: 'What is El Niño?',
      subtitle: 'Facts, effects, and common myths',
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
                    icon: Icons.public_rounded,
                    color: Color(0xFF4F6B9A),
                    size: 46,
                    radius: 14,
                    iconSize: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Everything you need to know about El Niño: what it is, how it affects the world, and what it means for the Philippines.',
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...elNinoSections.asMap().entries.map(
            (e) => _section(context, e.value, open: e.key == 0),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 14, 4, 8),
            child: Text(
              'Fact or Bluff?',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
          ...elNinoClaims.map((claim) => _claim(context, claim)),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              'This is general educational information based on public information from PAGASA and NOAA. It is not a forecast. For the current El Niño status and official advisories, check PAGASA.',
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
