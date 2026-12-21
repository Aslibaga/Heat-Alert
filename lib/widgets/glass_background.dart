import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Warm, layered screen background used by every Heat Alert screen.
///
/// The gradient and glow shapes are painted once and ignored by hit testing.
/// Content always sits on top with its own high-contrast glass surfaces.
class GlassBackground extends StatelessWidget {
  const GlassBackground({required this.child, required this.isDark, super.key});

  final Widget child;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final gradient = isDark
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF171310), Color(0xFF24160F), Color(0xFF1B1410)],
            stops: [0, 0.55, 1],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF8EF), Color(0xFFFFEFD9), Color(0xFFFBE3C4)],
            stops: [0, 0.5, 1],
          );

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
        Positioned(
          top: -140,
          right: -100,
          child: _Glow(
            size: 360,
            color: AppColors.amber.withValues(alpha: isDark ? 0.20 : 0.55),
          ),
        ),
        Positioned(
          bottom: -160,
          left: -140,
          child: _Glow(
            size: 420,
            color: AppColors.secondary.withValues(alpha: isDark ? 0.16 : 0.30),
          ),
        ),
        Positioned(
          top: 260,
          left: -90,
          child: _Glow(
            size: 260,
            color: AppColors.champagne.withValues(alpha: isDark ? 0.10 : 0.5),
          ),
        ),
        Positioned(
          bottom: 120,
          right: -80,
          child: _Glow(
            size: 240,
            color: AppColors.primary.withValues(alpha: isDark ? 0.14 : 0.12),
          ),
        ),
        // A soft top sheen keeps the header area light without a photograph.
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: isDark ? 0.03 : 0.34),
                    Colors.transparent,
                  ],
                  stops: const [0, 0.45],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
            stops: const [0, 1],
          ),
        ),
      ),
    );
  }
}
