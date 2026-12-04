import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/ui/ui.dart';

class WizardStepScaffold extends StatelessWidget {
  const WizardStepScaffold({
    super.key,
    required this.overline,
    required this.title,
    required this.body,
    required this.fields,
    required this.footer,
  });

  final String overline;
  final String title;
  final String body;

  final List<Widget> fields;

  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pp = theme.extension<PPColors>()!;

    return PPPinnedFooterLayout(
      footer: footer,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            overline.toUpperCase(),
            style: theme.textTheme.labelSmall!.copyWith(
              color: pp.onSurfaceFaint,
            ),
          ),
          const SizedBox(height: PPSpacing.s1),
          Text(title, style: theme.textTheme.headlineMedium),
          const SizedBox(height: PPSpacing.s1),
          Text(
            body,
            style: theme.textTheme.bodySmall!.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          for (final field in fields) ...[
            const SizedBox(height: PPSpacing.s4),
            field,
          ],
        ],
      ),
    );
  }
}
