import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/theme/theme.dart';
import 'package:pacepulse/core/ui/ui.dart';
import 'package:pacepulse/features/onboarding/domain/profile_draft.dart';
import 'package:pacepulse/features/onboarding/presentation/widgets/wizard_step_about.dart';
import 'package:pacepulse/features/onboarding/presentation/widgets/wizard_step_scaffold.dart';
import 'package:pacepulse/features/onboarding/presentation/widgets/wizard_step_units.dart';
import 'package:pacepulse/features/onboarding/presentation/wizard_controller.dart';

const _defaults = WizardDefaults(
  unitSystem: UnitSystem.metric,
  currentYear: 2026,
);

final List<dynamic> _overrides = [
  wizardDefaultsProvider.overrideWithValue(_defaults),
];

Widget wrap(Widget child) => ProviderScope(
  overrides: _overrides.cast(),
  child: MaterialApp(
    theme: ppLightTheme(),
    darkTheme: ppDarkTheme(),
    themeMode: ThemeMode.dark,
    home: Scaffold(body: child),
  ),
);

Finder fieldLabel(String text) => find.byWidgetPredicate(
  (w) => w is PPFieldLabel && w.text == text,
  description: 'PPFieldLabel("$text")',
);

void main() {
  testWidgets('WizardStepScaffold lays out on PPPinnedFooterLayout', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const WizardStepScaffold(
          overline: 'Step 1 of 4',
          title: 'Tell us about you',
          body: 'Body',
          fields: [Text('field')],
          footer: Text('footer'),
        ),
      ),
    );
    expect(find.byType(PPPinnedFooterLayout), findsOneWidget);
  });

  testWidgets('units and about steps label fields with PPFieldLabel', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(WizardStepUnits(onContinue: () {})));
    expect(fieldLabel(WizardCopy.unitsLabel), findsOneWidget);
    expect(fieldLabel(WizardCopy.weekStartLabel), findsOneWidget);

    await tester.pumpWidget(wrap(WizardStepAbout(onContinue: () {})));
    expect(fieldLabel(WizardCopy.bodyLabel), findsOneWidget);
  });
}
