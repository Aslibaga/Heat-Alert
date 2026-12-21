import 'package:flutter/material.dart';

import '../data/crops_data.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';

class CropsScreen extends StatelessWidget {
  const CropsScreen({super.key});

  static const List<String> generalTips = [
    'Plant where you can easily water by hand.',
    'Water early in the morning or late in the afternoon, at the roots.',
    'Cover the soil with mulch (dried leaves or rice straw).',
    'Reuse clean rinse water for plants, but avoid water with strong soap.',
    'Ask your Municipal Agriculture Office about the best varieties and planting times in your area.',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const accent = Color(0xFF4D7C0F);

    return HeatScreen(
      title: 'How to Plant',
      subtitle: 'Dry-season planting and crop tips',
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
                accent.withValues(alpha: 0.13),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(17),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const IconBadge(
                    icon: Icons.agriculture_rounded,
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
                          'Planting in the dry season',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Choose resilient crops and use water carefully to give your plants a strong start.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.4,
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
          Text(
            'Planting essentials',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          GlassSurface(
            borderRadius: BorderRadius.circular(18),
            blurSigma: 10,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
              child: Column(
                children: [
                  for (var index = 0; index < generalTips.length; index++) ...[
                    if (index > 0) const SoftDivider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 20,
                            color: accent,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              generalTips[index],
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.4,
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
          Text(
            'Choose a crop',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Select a crop to see planting steps and care tips.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 9),
          ...crops.map(
            (crop) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: GlassSurface(
                borderRadius: BorderRadius.circular(17),
                blurSigma: 8,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  leading: IconBadge(
                    icon: crop.icon,
                    color: accent,
                    size: 42,
                    radius: 12,
                    iconSize: 21,
                  ),
                  title: Text(
                    crop.name == crop.localName
                        ? crop.name
                        : '${crop.name} (${crop.localName})',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      'Water: ${crop.water}  ·  Harvest: ${crop.harvest}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CropDetailScreen(crop: crop),
                    ),
                  ),
                ),
              ),
            ),
          ),
          InfoBanner(
            icon: Icons.eco_outlined,
            message: 'Planting dates and results vary by location and variety. Confirm local advice with your Municipal Agriculture Office.',
            color: accent,
          ),
        ],
      ),
    );
  }
}

class CropDetailScreen extends StatelessWidget {
  final Crop crop;

  const CropDetailScreen({super.key, required this.crop});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const accent = Color(0xFF4D7C0F);

    return HeatScreen(
      title: crop.name,
      subtitle: 'Planting and care',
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
                accent.withValues(alpha: 0.14),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(17),
              child: Row(
                children: [
                  IconBadge(
                    icon: crop.icon,
                    color: accent,
                    size: 48,
                    radius: 14,
                    iconSize: 25,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          crop.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          crop.localName,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(
                  Icons.water_drop,
                  size: 17,
                  color: Color(0xFF2563EB),
                ),
                label: Text('Water: ${crop.water}'),
              ),
              Chip(
                avatar: const Icon(Icons.schedule, size: 17),
                label: Text('Harvest: ${crop.harvest}'),
              ),
              Chip(
                avatar: const Icon(
                  Icons.wb_sunny,
                  size: 17,
                  color: AppColors.secondary,
                ),
                label: Text(crop.sun),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _CropInfoCard(
            title: 'How to plant',
            icon: Icons.format_list_numbered_rounded,
            accent: accent,
            children: [
              for (var index = 0; index < crop.steps.length; index++)
                _CropStep(index: index + 1, text: crop.steps[index]),
            ],
          ),
          const SizedBox(height: 11),
          _CropInfoCard(
            title: 'Growing tips',
            icon: Icons.lightbulb_outline_rounded,
            accent: const Color(0xFFB45309),
            children: [
              for (final tip in crop.tips)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: Color(0xFFB45309),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          tip,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'General guidance only. Timing and results vary by variety, soil, and local weather. Confirm advice with your Municipal Agriculture Office.',
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _CropInfoCard extends StatelessWidget {
  const _CropInfoCard({
    required this.title,
    required this.icon,
    required this.accent,
    required this.children,
  });

  final String title;
  final IconData icon;
  final Color accent;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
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
                  color: accent,
                  size: 34,
                  radius: 10,
                  iconSize: 18,
                ),
                const SizedBox(width: 9),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _CropStep extends StatelessWidget {
  const _CropStep({required this.index, required this.text});

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF4D7C0F).withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$index',
              style: const TextStyle(
                color: Color(0xFF4D7C0F),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
