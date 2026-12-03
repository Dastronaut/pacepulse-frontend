import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/dev/gallery/gallery.dart';

void main() {
  test('is registered last in the gallery', () {
    expect(galleryPages.keys.last, 'Composites');
  });

  for (final dark in [true, false]) {
    testWidgets(
      'scrolls to the end without exceptions (${dark ? 'dark' : 'light'})',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(const MaterialApp(home: GalleryScreen()));
        if (!dark) {
          await tester.tap(find.byTooltip('Toggle theme'));
          await tester.pump();
        }
        await tester.ensureVisible(find.text('Composites'));
        await tester.tap(find.text('Composites'));
        await tester.pump(const Duration(milliseconds: 100));

        // Stepwise: a jump to the end never paints the middle sections, and a
        // RenderFlex overflow is only reported at paint time.
        final s = tester.state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(const Key('composites_list')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        for (var i = 0; i < 60; i++) {
          s.position.jumpTo(
            math.min(
              s.position.pixels + s.position.viewportDimension * 0.8,
              s.position.maxScrollExtent,
            ),
          );
          await tester.pump(const Duration(milliseconds: 100));
          expect(tester.takeException(), isNull);
          if (s.position.pixels == s.position.maxScrollExtent) break;
        }
        expect(s.position.pixels, s.position.maxScrollExtent);
      },
    );
  }
}
