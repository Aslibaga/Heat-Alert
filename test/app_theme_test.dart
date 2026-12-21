import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:elnino_prep/theme/app_theme.dart';

void main() {
  test('light and dark themes share the warm glass brand palette', () {
    final light = AppTheme.light;
    final dark = AppTheme.dark;

    expect(light.colorScheme.primary, AppColors.primary);
    expect(light.colorScheme.secondary, AppColors.secondary);
    expect(light.scaffoldBackgroundColor, AppColors.background);
    expect(AppColors.background, const Color(0xFFFFF8EF));
    expect(light.colorScheme.surface, AppColors.surface);
    expect(light.colorScheme.error, AppColors.emergencyRed);
    expect(light.colorScheme.onSurface, AppColors.primaryText);
    expect(light.colorScheme.onSurfaceVariant, AppColors.secondaryText);
    expect(light.colorScheme.outlineVariant, AppColors.border);
    expect(light.cardTheme.color, AppColors.cardSurface);

    expect(dark.brightness, Brightness.dark);
    expect(dark.colorScheme.primary, AppColors.secondary);
    expect(dark.colorScheme.secondary, AppColors.amber);
    expect(dark.scaffoldBackgroundColor, const Color(0xFF171310));
    expect(dark.cardTheme.color, AppColors.darkGlassSurface);
    expect(dark.colorScheme.onSurface, Colors.white);
    expect(dark.colorScheme.onSurfaceVariant, const Color(0xFFE0E0E0));
  });
}
