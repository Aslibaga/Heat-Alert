import 'package:flutter/material.dart';

/// Central warm-glass design tokens for Heat Alert.
abstract final class AppColors {
  // Brand palette
  static const primary = Color(0xFFC94F1D);
  static const secondary = Color(0xFFF07832);
  static const amber = Color(0xFFFFB347);
  static const champagne = Color(0xFFF6D7A7);
  static const cream = Color(0xFFFFF8EF);

  // Surfaces
  static const background = cream;
  static const surface = Color(0xFFFFFFFF);
  static const glassSurface = Color(0xE6FFFFFF); // 90% white
  static const glassBorder = Color(0xBFFFFFFF); // 75% white
  static const cardSurface = Color(0xF2FFFFFF); // 95% white
  static const darkGlassSurface = Color(0xD92B231C);
  static const darkGlassBorder = Color(0x2EFFFFFF);
  static const emergencyDialogSurface = Color(0xF7FFFFFF);
  static const darkEmergencyDialogSurface = Color(0xF5201915);

  // Content
  static const primaryText = Color(0xFF202832);
  static const secondaryText = Color(0xFF424B55);
  static const mutedText = Color(0xFF747D87);

  // Status
  static const emergencyRed = Color(0xFFD83B3B);
  static const warningAmber = Color(0xFFB7791F);
  static const safetyGreen = Color(0xFF287D65);

  // Lines and highlights
  static const border = Color(0xFFEADCCB);
  static const highlight = Color(0xFFFFE3B8);
}

abstract final class AppTheme {
  static const glassBlurSigma = 14.0;
  static const glassRadius = 20.0;
  static const pageMaxWidth = 760.0;

  static final ThemeData light = _build(dark: false);
  static final ThemeData dark = _build(dark: true);

  static ThemeData _build({required bool dark}) {
    final scheme = dark
        ? const ColorScheme.dark(
            primary: AppColors.secondary,
            onPrimary: Color(0xFF2A160A),
            secondary: AppColors.amber,
            onSecondary: Color(0xFF2A160A),
            tertiary: AppColors.champagne,
            onTertiary: Color(0xFF2A160A),
            surface: Color(0xFF241D18),
            onSurface: Color(0xFFFFFFFF),
            onSurfaceVariant: Color(0xFFE0E0E0),
            error: Color(0xFFFF7A7A),
            onError: Color(0xFF3A0A0A),
            outline: AppColors.darkGlassBorder,
            outlineVariant: Color(0x33FFFFFF),
            surfaceContainerLowest: Color(0xFF171310),
            surfaceContainerLow: Color(0xFF241D18),
            surfaceContainer: Color(0xFF2B231C),
            surfaceContainerHigh: Color(0xFF332A22),
            surfaceContainerHighest: Color(0xFF3D332A),
          )
        : const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            secondary: AppColors.secondary,
            onSecondary: Colors.white,
            tertiary: Color(0xFFB7791F),
            onTertiary: Colors.white,
            surface: AppColors.surface,
            onSurface: AppColors.primaryText,
            onSurfaceVariant: AppColors.secondaryText,
            error: AppColors.emergencyRed,
            onError: Colors.white,
            outline: AppColors.glassBorder,
            outlineVariant: AppColors.border,
            surfaceContainerLowest: Color(0xFFFFFFFF),
            surfaceContainerLow: Color(0xCCFFFFFF),
            surfaceContainer: Color(0xE6FFFFFF),
            surfaceContainerHigh: Color(0xF2FFFFFF),
            surfaceContainerHighest: Color(0xFFFFFFFF),
          );

    final base = ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark
          ? const Color(0xFF171310)
          : AppColors.background,
    );

    final borderColor = dark ? AppColors.darkGlassBorder : AppColors.border;
    final muted = dark ? const Color(0xFFE0E0E0) : AppColors.mutedText;
    final shadow = Colors.black.withValues(alpha: dark ? 0.35 : 0.08);

    final textTheme = base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall?.copyWith(
        fontWeight: FontWeight.w900,
        letterSpacing: -1,
        color: scheme.onSurface,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        color: scheme.onSurface,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
        color: scheme.onSurface,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: scheme.onSurface,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      titleSmall: base.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(
        color: scheme.onSurface,
        height: 1.4,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        color: scheme.onSurface,
        height: 1.4,
      ),
      bodySmall: base.textTheme.bodySmall?.copyWith(
        color: scheme.onSurfaceVariant,
        height: 1.35,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
      labelSmall: base.textTheme.labelSmall?.copyWith(
        color: muted,
        letterSpacing: 0.3,
      ),
    );

    return base.copyWith(
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleSpacing: 4,
        iconTheme: IconThemeData(color: scheme.onSurface, size: 22),
        actionsIconTheme: IconThemeData(color: scheme.onSurface, size: 22),
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: dark ? AppColors.darkGlassSurface : AppColors.cardSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: shadow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.glassRadius),
          side: BorderSide(color: borderColor),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: dark ? AppColors.amber : AppColors.primary,
          side: BorderSide(
            color: (dark ? AppColors.amber : AppColors.primary).withValues(
              alpha: 0.45,
            ),
          ),
          backgroundColor: dark
              ? Colors.white.withValues(alpha: 0.04)
              : Colors.white.withValues(alpha: 0.55),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: dark ? AppColors.amber : AppColors.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.white.withValues(alpha: 0.82),
        hintStyle: TextStyle(color: muted, fontWeight: FontWeight.w500),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: dark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.white.withValues(alpha: 0.62),
        selectedColor: scheme.primary.withValues(alpha: 0.16),
        labelStyle: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        secondaryLabelStyle: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        side: BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        showCheckmark: false,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : (dark ? const Color(0xFFB8AFA6) : Colors.white),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : (dark
                    ? Colors.white.withValues(alpha: 0.14)
                    : AppColors.champagne.withValues(alpha: 0.65)),
        ),
        trackOutlineColor: WidgetStatePropertyAll(
          dark ? Colors.white.withValues(alpha: 0.12) : AppColors.border,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: BorderSide(color: dark ? Colors.white38 : AppColors.border),
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : Colors.transparent,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.primary.withValues(alpha: 0.16),
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
        trackHeight: 5,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: dark ? const Color(0xFF2A221C) : AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: borderColor),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: dark ? const Color(0xFF241D18) : AppColors.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: dark
            ? const Color(0xFF241D18)
            : AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        showDragHandle: true,
        dragHandleColor: dark ? Colors.white24 : AppColors.border,
      ),
      dividerTheme: DividerThemeData(color: borderColor, thickness: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.primary.withValues(alpha: 0.14),
        linearMinHeight: 8,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? const Color(0xFF3D332A) : AppColors.primaryText,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      expansionTileTheme: ExpansionTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        collapsedIconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        collapsedTextColor: scheme.onSurface,
        shape: const Border(),
        collapsedShape: const Border(),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: dark
              ? const Color(0xFF3D332A)
              : AppColors.primaryText.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
