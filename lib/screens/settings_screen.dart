import 'package:flutter/material.dart';

import '../services/app_preferences.dart';
import '../services/heat_notification_service.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';
import '../widgets/main_navigation.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Color get _accent => Theme.of(context).colorScheme.primary;
  Color get _ink => Theme.of(context).colorScheme.onSurface;
  Color get _muted => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get _line => Theme.of(context).colorScheme.outlineVariant;
  final _preferences = AppPreferences.instance;

  @override
  Widget build(BuildContext context) {
    return HeatScreen(
      title: 'Settings',
      subtitle: 'Manage your application preferences',
      bottomNavigationBar: const MainNavigationBar(
        currentTab: MainTab.settings,
      ),
      centerContent: true,
      maxContentWidth: 640,
      child: AnimatedBuilder(
        animation: _preferences,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _section(
              'Notification Settings',
              Icons.notifications_none_rounded,
              [
                _toggleTile(
                  Icons.notifications_active_outlined,
                  'Push Notifications',
                  'Receive important system announcements.',
                  _preferences.pushNotifications,
                  _preferences.setPushNotifications,
                ),
                _divider(),
                _toggleTile(
                  Icons.wb_sunny_outlined,
                  'Weather Alerts',
                  'Receive extreme heat and weather warnings.',
                  _preferences.weatherAlerts,
                  _preferences.setWeatherAlerts,
                ),
                _divider(),
                _toggleTile(
                  Icons.water_drop_outlined,
                  'Water Shortage Alerts',
                  'Receive water conservation advisories.',
                  _preferences.waterShortageAlerts,
                  _preferences.setWaterShortageAlerts,
                ),
                _divider(),
                _toggleTile(
                  Icons.thermostat_auto_rounded,
                  'Heat Warning Notifications',
                  'Use official PAGASA heat-index categories.',
                  _preferences.heatWarningsEnabled,
                  (value) async {
                    await _preferences.setHeatWarningsEnabled(value);
                    if (value &&
                        !await HeatNotificationService.permissionGranted()) {
                      await _showPermissionGuide();
                    }
                  },
                ),
                _toggleTile(
                  Icons.warning_amber_rounded,
                  'Caution Alerts',
                  '27°C to 32°C.',
                  _preferences.cautionAlerts,
                  (value) => _preferences.setCategoryAlert('Caution', value),
                ),
                _toggleTile(
                  Icons.warning_amber_rounded,
                  'Extreme Caution Alerts',
                  '33°C to 41°C.',
                  _preferences.extremeCautionAlerts,
                  (value) =>
                      _preferences.setCategoryAlert('Extreme Caution', value),
                ),
                _toggleTile(
                  Icons.local_fire_department_rounded,
                  'Danger Alerts',
                  '42°C to 51°C.',
                  _preferences.dangerAlerts,
                  (value) => _preferences.setCategoryAlert('Danger', value),
                ),
                _toggleTile(
                  Icons.emergency_rounded,
                  'Extreme Danger Alerts',
                  '52°C and above.',
                  _preferences.extremeDangerAlerts,
                  (value) =>
                      _preferences.setCategoryAlert('Extreme Danger', value),
                ),
              ],
            ),
            _section('App Preferences', Icons.tune_rounded, [
              _languageTile(),
              _divider(),
              _themeModeTile(),
            ]),
            _section('About and Support', Icons.info_outline_rounded, [
              _actionTile(
                Icons.info_outline_rounded,
                'About the Application',
                'Learn about the purpose of El Niño preparedness.',
                () => _openInfo('About the Application', _aboutText),
              ),
              _divider(),
              _actionTile(
                Icons.help_outline_rounded,
                'Help and Support',
                'View instructions and frequently asked questions.',
                () => _openInfo('Help and Support', _helpText),
              ),
              _divider(),
              _actionTile(
                Icons.privacy_tip_outlined,
                'Privacy Policy',
                'View how application information is handled.',
                () => _openInfo('Privacy Policy', _privacyText),
              ),
              _divider(),
              _actionTile(
                Icons.description_outlined,
                'Terms and Conditions',
                'Review the application usage terms.',
                () => _openInfo('Terms and Conditions', _termsText),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, IconData icon, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 4, 9),
          child: Row(
            children: [
              Icon(icon, size: 20, color: _accent),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
            ],
          ),
        ),
        GlassSurface(
          borderRadius: BorderRadius.circular(18),
          blurSigma: 10,
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _actionTile(
    IconData icon,
    String title,
    String description,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _icon(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: TextStyle(fontSize: 12, color: _muted, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, color: _muted),
          ],
        ),
      ),
    );
  }

  Widget _toggleTile(
    IconData icon,
    String title,
    String description,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          _icon(icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: TextStyle(fontSize: 12, color: _muted, height: 1.35),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _icon(IconData icon) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: _accent.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, color: _accent, size: 21),
  );

  Widget _divider() => Divider(height: 1, indent: 66, color: _line);

  Widget _languageTile() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          _icon(Icons.language_rounded),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Language',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Choose English or Filipino.',
                  style: TextStyle(fontSize: 12, color: _muted),
                ),
              ],
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _preferences.language,
              borderRadius: BorderRadius.circular(12),
              items: const [
                DropdownMenuItem(value: 'English', child: Text('English')),
                DropdownMenuItem(value: 'Filipino', child: Text('Filipino')),
              ],
              onChanged: (value) {
                if (value != null) _preferences.setLanguage(value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _themeModeTile() {
    final mode = _preferences.themeMode;
    final description = switch (mode) {
      AppThemeMode.system => 'Following your device appearance.',
      AppThemeMode.light => 'Always use the light theme.',
      AppThemeMode.dark => 'Always use the dark theme.',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _icon(Icons.contrast_rounded),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Appearance',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: TextStyle(fontSize: 12, color: _muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _themeChoice(
                  'Auto',
                  Icons.brightness_auto_rounded,
                  AppThemeMode.system,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _themeChoice(
                  'Light',
                  Icons.light_mode_outlined,
                  AppThemeMode.light,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _themeChoice(
                  'Dark',
                  Icons.dark_mode_outlined,
                  AppThemeMode.dark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _themeChoice(String label, IconData icon, AppThemeMode mode) {
    final selected = _preferences.themeMode == mode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = Theme.of(context).colorScheme.primary;

    return Material(
      color: selected
          ? accent.withValues(alpha: isDark ? 0.22 : 0.12)
          : Colors.white.withValues(alpha: isDark ? 0.04 : 0.5),
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: () => _preferences.setThemeMode(mode),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected ? accent.withValues(alpha: 0.45) : _line,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 19, color: selected ? accent : _muted),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? accent : _muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openInfo(String title, String content) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            child: Text(content, style: const TextStyle(height: 1.45)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showPermissionGuide() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enable notification permission'),
        content: const Text(
          'Open Android Settings, select this app, then enable Notifications.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  static const _aboutText =
      'Heat Alert helps communities monitor heat and dry-period risks, prepare emergency supplies, and access water, crop, health, and safety guidance. Awareness and early preparation can reduce harm to families, farms, and communities.';
  static const _helpText =
      '1. Check the Home page for current heat conditions and the seven-day forecast.\n\n2. Use Weather and Alerts for safety information.\n\n3. Use the side drawer for Emergency Hotlines, Quick Guides, and preparedness tools.\n\nFrequently asked questions:\n\n• Where is my location used? Location is used to request nearby weather information.\n• Where should official warnings come from? Follow PAGASA and announcements from your local government.';
  static const _privacyText =
      'This application stores settings on this device using local app storage. Location and weather requests are used to provide relevant weather information. Notification choices are preferences and do not replace official warning services.';
  static const _termsText =
      'The information in this application is for general preparedness and educational purposes. Weather and forecast information may change and should be confirmed with official government sources. Users should follow instructions from PAGASA, disaster-risk offices, emergency responders, and local authorities.';
}
