import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:elnino_prep/theme/app_theme.dart';
import 'package:elnino_prep/widgets/glass_background.dart';

void main() {
  for (final size in [const Size(320, 640), const Size(412, 915)]) {
    for (final isDark in [false, true]) {
      testWidgets('warm glass background renders at ${size.width.toInt()}px '
          '(${isDark ? 'dark' : 'light'})', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            theme: isDark ? AppTheme.dark : AppTheme.light,
            builder: (context, child) => GlassBackground(
              isDark: isDark,
              child: child ?? const SizedBox.shrink(),
            ),
            home: const Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(child: Text('Heat Alert')),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Heat Alert'), findsOneWidget);
        // The redesign intentionally replaced the busy heatwave photo with
        // a warm gradient and soft glow shapes.
        expect(find.byType(Image), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
