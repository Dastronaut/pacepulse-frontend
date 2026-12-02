import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/core/platform/share_gateway.dart';
import 'package:pacepulse/mock/platform/mock_share_gateway.dart';

void main() {
  Future<void> pumpShare(
    WidgetTester tester,
    Future<void> Function(BuildContext, ShareGateway) share,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ppDarkTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => share(context, const MockShareGateway()),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(MockCopy.shareSheet), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  testWidgets('shareText shows the mock share toast', (tester) async {
    await pumpShare(tester, (c, g) => g.shareText(c, 'hello'));
  });

  testWidgets('shareLink shows the mock share toast', (tester) async {
    await pumpShare(
      tester,
      (c, g) => g.shareLink(c, Uri.parse('https://pacepulse.app/x')),
    );
  });
}
