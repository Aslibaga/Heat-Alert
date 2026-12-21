import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'glass_surface.dart';

enum MainTab {
  home('/home'),
  updates('/updates'),
  emergency('/emergency'),
  alerts('/alerts'),
  settings('/settings');

  const MainTab(this.route);

  final String route;
}

/// Floating glass bottom navigation shared by the five primary destinations.
class MainNavigationBar extends StatelessWidget {
  const MainNavigationBar({super.key, required this.currentTab});

  final MainTab currentTab;

  void _select(BuildContext context, MainTab tab) {
    if (tab == currentTab) return;
    Navigator.of(
      context,
      rootNavigator: true,
    ).pushNamedAndRemoveUntil(tab.route, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedColor = theme.colorScheme.primary;
    final muted = theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: GlassSurface(
        borderRadius: BorderRadius.circular(26),
        blurSigma: 18,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 7, 6, 7),
            child: Row(
              children: [
                _NavigationItem(
                  tab: MainTab.home,
                  currentTab: currentTab,
                  icon: Icons.home_rounded,
                  label: 'Home',
                  selectedColor: selectedColor,
                  mutedColor: muted,
                  onTap: () => _select(context, MainTab.home),
                ),
                _NavigationItem(
                  tab: MainTab.updates,
                  currentTab: currentTab,
                  icon: Icons.play_circle_fill_rounded,
                  label: 'Updates',
                  selectedColor: selectedColor,
                  mutedColor: muted,
                  onTap: () => _select(context, MainTab.updates),
                ),
                _NavigationItem(
                  tab: MainTab.emergency,
                  currentTab: currentTab,
                  icon: Icons.phone_in_talk_rounded,
                  label: 'Emergency',
                  selectedColor: selectedColor,
                  mutedColor: muted,
                  onTap: () => _select(context, MainTab.emergency),
                  emergency: true,
                ),
                _NavigationItem(
                  tab: MainTab.alerts,
                  currentTab: currentTab,
                  icon: Icons.notifications_active_outlined,
                  label: 'Alerts',
                  selectedColor: selectedColor,
                  mutedColor: muted,
                  onTap: () => _select(context, MainTab.alerts),
                ),
                _NavigationItem(
                  tab: MainTab.settings,
                  currentTab: currentTab,
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  selectedColor: selectedColor,
                  mutedColor: muted,
                  onTap: () => _select(context, MainTab.settings),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.tab,
    required this.currentTab,
    required this.icon,
    required this.label,
    required this.selectedColor,
    required this.mutedColor,
    required this.onTap,
    this.emergency = false,
  });

  final MainTab tab;
  final MainTab currentTab;
  final IconData icon;
  final String label;
  final Color selectedColor;
  final Color mutedColor;
  final VoidCallback onTap;
  final bool emergency;

  @override
  Widget build(BuildContext context) {
    final selected = tab == currentTab;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  width: emergency ? 32 : 38,
                  height: 30,
                  decoration: BoxDecoration(
                    gradient: emergency
                        ? const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.secondary, AppColors.primary],
                          )
                        : null,
                    color: emergency
                        ? null
                        : selected
                        ? selectedColor.withValues(alpha: isDark ? 0.24 : 0.13)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    border: !emergency && selected
                        ? Border.all(
                            color: selectedColor.withValues(alpha: 0.18),
                          )
                        : null,
                    boxShadow: emergency
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    icon,
                    size: emergency ? 18 : 21,
                    color: emergency
                        ? Colors.white
                        : selected
                        ? selectedColor
                        : mutedColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.1,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? selectedColor : mutedColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
