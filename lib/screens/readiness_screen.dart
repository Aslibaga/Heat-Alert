import 'package:flutter/material.dart';

import '../data/readiness_data.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';

class ReadinessScreen extends StatefulWidget {
  const ReadinessScreen({super.key});

  @override
  State<ReadinessScreen> createState() => _ReadinessScreenState();
}

class _ReadinessScreenState extends State<ReadinessScreen> {
  int _index = 0;
  bool _done = false;
  final List<int?> _answers = List.filled(readinessQuestions.length, null);

  // 2 = Yes, 1 = Partly, 0 = No
  void _answer(int value) {
    setState(() {
      _answers[_index] = value;
      if (_index < readinessQuestions.length - 1) {
        _index++;
      } else {
        _done = true;
      }
    });
  }

  void _back() {
    if (_index > 0) setState(() => _index--);
  }

  void _restart() {
    setState(() {
      _index = 0;
      _done = false;
      for (var i = 0; i < _answers.length; i++) {
        _answers[i] = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return HeatScreen(
      title: 'Am I Prepared?',
      subtitle: 'Household readiness check',
      centerContent: true,
      maxContentWidth: 680,
      child: _done ? _buildResult() : _buildQuestion(),
    );
  }

  Widget _buildQuestion() {
    final q = readinessQuestions[_index];
    final total = readinessQuestions.length;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        GlassSurface(
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Question ${_index + 1} of $total',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${((_index) / total * 100).round()}%',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: _index / total,
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        GlassSurface(
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RiskPill(
                  label: q.category,
                  color: AppColors.secondary,
                  icon: q.icon,
                  compact: true,
                ),
                const SizedBox(height: 14),
                Text(
                  q.text,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 18),
                _answerButton(
                  'Yes',
                  'Ready for this',
                  AppColors.safetyGreen,
                  Icons.check_circle_outline_rounded,
                  2,
                ),
                const SizedBox(height: 9),
                _answerButton(
                  'Partly',
                  'Needs some work',
                  Color(0xFFB7791F),
                  Icons.adjust_rounded,
                  1,
                ),
                const SizedBox(height: 9),
                _answerButton(
                  'No',
                  'Not prepared yet',
                  AppColors.emergencyRed,
                  Icons.cancel_outlined,
                  0,
                ),
                if (_index > 0) ...[
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton.icon(
                      onPressed: _back,
                      icon: const Icon(Icons.arrow_back_rounded, size: 17),
                      label: const Text('Previous question'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        InfoBanner(
          icon: Icons.privacy_tip_outlined,
          message: 'Answers stay on this device. This check is general preparedness guidance, not an official assessment.',
          color: AppColors.safetyGreen,
        ),
      ],
    );
  }

  Widget _answerButton(
    String label,
    String hint,
    Color color,
    IconData icon,
    int value,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.white.withValues(alpha: 0.68),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _answer(value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.32)),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: color,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      hint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: color, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResult() {
    final n = readinessQuestions.length;
    final score = _answers.fold<int>(0, (sum, a) => sum + (a ?? 0));
    final pct = score / (n * 2);

    String level;
    Color color;
    IconData levelIcon;
    if (pct >= 0.8) {
      level = 'Well Prepared';
      color = AppColors.safetyGreen;
      levelIcon = Icons.verified_rounded;
    } else if (pct >= 0.5) {
      level = 'Getting There';
      color = const Color(0xFFB7791F);
      levelIcon = Icons.trending_up_rounded;
    } else {
      level = 'Needs Attention';
      color = AppColors.emergencyRed;
      levelIcon = Icons.priority_high_rounded;
    }

    // Questions answered Partly or No, with "No" first
    final gaps = <int>[
      for (var i = 0; i < n; i++)
        if ((_answers[i] ?? 0) < 2) i,
    ];
    gaps.sort((a, b) => (_answers[a] ?? 0).compareTo(_answers[b] ?? 0));
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        GlassSurface(
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Text(
                  'YOUR READINESS SCORE',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${(pct * 100).round()}%',
                  style: TextStyle(
                    fontSize: 58,
                    fontWeight: FontWeight.w900,
                    height: 1,
                    letterSpacing: -2,
                    color: color,
                  ),
                ),
                const SizedBox(height: 10),
                RiskPill(label: level, color: color, icon: levelIcon),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 9,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.14),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (gaps.isEmpty)
          GlassSurface(
            borderRadius: BorderRadius.circular(18),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.celebration_outlined,
                    color: AppColors.safetyGreen,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Great job! You answered Yes to everything. Keep your supplies checked and rotated.',
                      style: TextStyle(height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          )
        else ...[
          SectionHeader(
            title: 'What you can improve',
            subtitle:
                '${gaps.length} area${gaps.length == 1 ? '' : 's'} to strengthen',
            icon: Icons.tips_and_updates_outlined,
          ),
          ...gaps.map((i) {
            final q = readinessQuestions[i];
            final isNo = (_answers[i] ?? 0) == 0;
            final c = isNo ? AppColors.emergencyRed : const Color(0xFFB7791F);
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: GlassSurface(
                borderRadius: BorderRadius.circular(17),
                blurSigma: 10,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconBadge(
                            icon: q.icon,
                            color: c,
                            size: 36,
                            radius: 11,
                            iconSize: 19,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              '${q.category} · ${isNo ? 'No' : 'Partly'}',
                              style: TextStyle(
                                color: c,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Text(
                        q.text,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        q.suggestion,
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _restart,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Retake assessment'),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            'This is general preparedness guidance. Follow your local government and PAGASA for official advisories.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
          ),
        ),
      ],
    );
  }
}
