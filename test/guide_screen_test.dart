import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:elnino_prep/data/guides_data.dart';
import 'package:elnino_prep/screens/crops_screen.dart';
import 'package:elnino_prep/screens/guide_screen.dart';

void main() {
  for (final width in [320.0, 1000.0]) {
    testWidgets('all guides render at ${width.toInt()}px width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final guide in guides) {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey(guide.title),
            home: GuideScreen(guide: guide),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(guide.introduction), findsOneWidget);
        await tester.scrollUntilVisible(find.text(guide.reminder), 400);
        await tester.pumpAndSettle();
        expect(find.text(guide.reminder), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      await tester.pumpWidget(
        const MaterialApp(key: ValueKey('crops'), home: CropsScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Planting in the dry season'), findsOneWidget);
      expect(find.text('Planting essentials'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
