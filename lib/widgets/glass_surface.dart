import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Frosted glass container used for cards, sheets, the drawer and navigation.
///
/// The surface stays highly opaque (90–95% white in light mode) so text keeps
/// strong contrast, while the backdrop blur and translucent border supply the
/// glass depth. The inner [Material] is intentional: descendants such as
/// [InkWell] keep working and inherit the same surface color.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    required this.child,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(AppTheme.glassRadius),
    ),
    this.color,
    this.blurSigma = AppTheme.glassBlurSigma,
    this.borderColor,
    this.gradient,
    this.padding,
    this.margin,
    this.elevated = true,
    super.key,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final Color? color;
  final double blurSigma;
  final Color? borderColor;
  final Gradient? gradient;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor =
        color ?? (isDark ? AppColors.darkGlassSurface : AppColors.cardSurface);
    final resolvedBorder =
        borderColor ??
        (isDark ? AppColors.darkGlassBorder : AppColors.glassBorder);

    Widget surface = Material(
      color: surfaceColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(color: resolvedBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          gradient:
              gradient ??
              LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: isDark ? 0.08 : 0.28),
                  Colors.white.withValues(alpha: isDark ? 0.01 : 0.04),
                ],
              ),
        ),
        child: padding == null
            ? child
            : Padding(padding: padding!, child: child),
      ),
    );

    if (blurSigma > 0) {
      surface = ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: surface,
        ),
      );
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.32 : 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
                if (!isDark)
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
              ]
            : null,
      ),
      child: RepaintBoundary(child: surface),
    );
  }
}
