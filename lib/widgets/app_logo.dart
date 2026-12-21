import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Heat Alert brand mark, loaded from `lib/assets/logo.png`.
///
/// The source art is a square PNG with a circular badge, so it is clipped to a
/// circle and given a soft warm shadow instead of a painted background.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40, this.glow = true});

  final double size;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: glow
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.22),
                  blurRadius: size * 0.35,
                  offset: Offset(0, size * 0.10),
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'lib/assets/logo.png',
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        semanticLabel: 'Heat Alert logo',
        errorBuilder: (context, error, stackTrace) => Icon(
          Icons.wb_sunny_rounded,
          size: size * 0.55,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
