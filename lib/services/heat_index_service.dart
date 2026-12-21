import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum HeatIndexCategory {
  notHazardous,
  caution,
  extremeCaution,
  danger,
  extremeDanger,
}

class HeatIndexService {
  static const double cautionThresholdC = 27;
  static const double extremeCautionThresholdC = 33;
  static const double dangerThresholdC = 42;
  static const double extremeDangerThresholdC = 52;

  static HeatIndexCategory classify(double value) {
    if (value >= extremeDangerThresholdC) {
      return HeatIndexCategory.extremeDanger;
    }
    if (value >= dangerThresholdC) return HeatIndexCategory.danger;
    if (value >= extremeCautionThresholdC) {
      return HeatIndexCategory.extremeCaution;
    }
    if (value >= cautionThresholdC) return HeatIndexCategory.caution;
    return HeatIndexCategory.notHazardous;
  }

  static String name(HeatIndexCategory category) {
    switch (category) {
      case HeatIndexCategory.notHazardous:
        return 'Not Hazardous';
      case HeatIndexCategory.caution:
        return 'Caution';
      case HeatIndexCategory.extremeCaution:
        return 'Extreme Caution';
      case HeatIndexCategory.danger:
        return 'Danger';
      case HeatIndexCategory.extremeDanger:
        return 'Extreme Danger';
    }
  }

  static Color color(HeatIndexCategory category) {
    switch (category) {
      case HeatIndexCategory.notHazardous:
        return AppColors.safetyGreen;
      case HeatIndexCategory.caution:
        return AppColors.warningAmber;
      case HeatIndexCategory.extremeCaution:
        return AppColors.secondary;
      case HeatIndexCategory.danger:
      case HeatIndexCategory.extremeDanger:
        return AppColors.emergencyRed;
    }
  }

  static String recommendation(HeatIndexCategory category) {
    switch (category) {
      case HeatIndexCategory.notHazardous:
        return 'Heat risk is generally low. Continue normal precautions and stay hydrated.';
      case HeatIndexCategory.caution:
        return 'Prolonged exposure may cause fatigue. Take breaks and stay hydrated.';
      case HeatIndexCategory.extremeCaution:
        return 'Heat cramps and heat exhaustion are possible. Limit prolonged outdoor activities and drink plenty of water.';
      case HeatIndexCategory.danger:
        return 'Heat cramps and heat exhaustion are likely; continued exposure may cause heat stroke. Avoid prolonged outdoor exposure and stay in a cool or shaded area.';
      case HeatIndexCategory.extremeDanger:
        return 'Heat stroke is imminent under these conditions. Avoid outdoor exposure and move to a cool, safe environment.';
    }
  }
}
