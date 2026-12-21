import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/heat_emergency_alert.dart';
import '../screens/heat_illness_screen.dart';
import '../services/heat_index_service.dart';
import '../theme/app_theme.dart';
import 'glass_surface.dart';

class EmergencyAlertDialog extends StatelessWidget {
  const EmergencyAlertDialog({
    required this.alert,
    required this.onAcknowledge,
    super.key,
  });

  final HeatEmergencyAlert alert;
  final Future<void> Function() onAcknowledge;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final theme = Theme.of(context);
    final category = alert.category;
    const severity = AppColors.emergencyRed;
    final primaryText = theme.colorScheme.onSurface;
    final secondaryText = theme.colorScheme.onSurfaceVariant;
    final title = category == HeatIndexCategory.extremeDanger
        ? 'EXTREME DANGER – HEATSTROKE RISK'
        : 'EXTREME HEAT DANGER';
    final height = math.max(0.0, size.height - 48);

    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(
          horizontal: size.width < 360 ? 12 : 24,
          vertical: 24,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: GlassSurface(
          borderRadius: BorderRadius.circular(18),
          color: theme.brightness == Brightness.dark
              ? AppColors.darkEmergencyDialogSurface
              : AppColors.emergencyDialogSurface,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 480, maxHeight: height),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 30,
                        color: severity,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: 3),
                          child: Text(
                            'HEAT ALERT – EMERGENCY ADVISORY',
                            style: TextStyle(
                              color: severity,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (alert.isTest) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'TEST ALERT · NOT A LIVE WEATHER WARNING',
                      style: TextStyle(
                        color: AppColors.warningAmber,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 13),
                  Text(
                    title,
                    style: TextStyle(
                      color: severity,
                      fontSize: 23,
                      height: 1.12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: severity.withValues(
                        alpha: theme.brightness == Brightness.dark
                            ? 0.16
                            : 0.06,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: severity.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${alert.heatIndexC.toStringAsFixed(1)}°C',
                          style: TextStyle(
                            color: severity,
                            fontSize: 34,
                            height: 1,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'CURRENT HEAT INDEX',
                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: severity,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            HeatIndexService.name(category).toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    HeatIndexService.recommendation(category),
                    style: TextStyle(
                      color: primaryText,
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Text(
                    'IMMEDIATE PRECAUTIONS',
                    style: TextStyle(
                      color: severity,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 7),
                  for (final instruction in [
                    'Move to a cool, shaded or air-conditioned place.',
                    'Stop strenuous activity and avoid outdoor exposure.',
                    'Drink water if you are alert and able to swallow.',
                    'Seek urgent medical help for confusion, fainting or other severe symptoms.',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle, size: 16, color: severity),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              instruction,
                              style: TextStyle(
                                color: primaryText,
                                fontSize: 13,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 9),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: severity,
                        side: BorderSide(color: severity),
                      ),
                      onPressed: () =>
                          Navigator.of(context, rootNavigator: true).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => const HeatIllnessScreen(),
                            ),
                          ),
                      child: const Text(
                        'VIEW SAFETY INSTRUCTIONS',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: severity,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        await onAcknowledge();
                        if (context.mounted) {
                          Navigator.of(context, rootNavigator: true).pop();
                        }
                      },
                      child: const Text('I UNDERSTAND'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
