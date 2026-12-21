import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/checklist_data.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  static const _key = 'checklist_done';
  final Set<String> _done = {};
  bool _loading = true;

  int get _total =>
      checklistSections.fold<int>(0, (sum, s) => sum + s.items.length);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _done.addAll(prefs.getStringList(_key) ?? []);
    } catch (_) {
      // If storage fails, the checklist still works for this session
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, _done.toList());
    } catch (_) {}
  }

  void _toggle(String id, bool value) {
    setState(() {
      if (value) {
        _done.add(id);
      } else {
        _done.remove(id);
      }
    });
    _save();
  }

  Future<void> _confirmReset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset checklist?'),
        content: const Text('This will uncheck all items.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true) {
      setState(() => _done.clear());
      _save();
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _total == 0 ? 0.0 : _done.length / _total;
    final theme = Theme.of(context);

    return HeatScreen(
      title: 'My Checklist',
      subtitle: 'Track your preparation tasks',
      actions: [
        IconButton(
          tooltip: 'Reset checklist',
          onPressed: _confirmReset,
          icon: const Icon(Icons.restart_alt_rounded),
        ),
      ],
      centerContent: true,
      child: _loading
          ? const HeatLoading(message: 'Loading your checklist')
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                GlassSurface(
                  borderRadius: BorderRadius.circular(22),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const IconBadge(
                              icon: Icons.task_alt_rounded,
                              color: AppColors.secondary,
                              size: 42,
                              radius: 13,
                              iconSize: 22,
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${_done.length} of $_total done',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  Text(
                                    progress >= 1
                                        ? 'Everything is checked. Keep supplies fresh.'
                                        : 'A little preparation goes a long way.',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            RiskPill(
                              label: '${(progress * 100).round()}%',
                              color: progress >= 1
                                  ? AppColors.safetyGreen
                                  : AppColors.primary,
                              compact: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 13),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ...checklistSections.map((section) {
                  final sectionDone = section.items
                      .where((item) => _done.contains(item.id))
                      .length;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: GlassSurface(
                      borderRadius: BorderRadius.circular(20),
                      blurSigma: 10,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 13, 14, 6),
                            child: Row(
                              children: [
                                IconBadge(
                                  icon: section.icon,
                                  color: section.color,
                                  size: 36,
                                  radius: 11,
                                  iconSize: 19,
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Text(
                                    section.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Text(
                                  '$sectionDone/${section.items.length}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...section.items.map((item) {
                            final checked = _done.contains(item.id);
                            return CheckboxListTile(
                              value: checked,
                              activeColor: section.color,
                              controlAffinity: ListTileControlAffinity.leading,
                              dense: true,
                              visualDensity: VisualDensity.compact,
                              title: Text(
                                item.text,
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.3,
                                  decoration: checked
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: checked
                                      ? theme.colorScheme.onSurfaceVariant
                                      : theme.colorScheme.onSurface,
                                ),
                              ),
                              onChanged: (v) => _toggle(item.id, v ?? false),
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                }),
                InfoBanner(
                  icon: Icons.inventory_2_outlined,
                  message: 'Recheck stored water, food, medicine, and documents every few months. Replace expired supplies.',
                  color: AppColors.safetyGreen,
                ),
              ],
            ),
    );
  }
}
