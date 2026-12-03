import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../foundations/pp_spinner.dart';

// Flow 3 History: "June 2026 · 9 workouts · 64.2 km"; Flow 6 Devices:
// "Found nearby" + spinner.
const double _trailingSize = 11;
const double _spinnerSize = 14;

/// Overline section title with an optional right-aligned mono trailing and
/// an inline busy spinner. No background, divider or padding.
class PPSectionHeader extends StatelessWidget {
  const PPSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.busy = false,
  });

  final String title;
  final String? trailing;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final faint = Theme.of(context).extension<PPColors>()!.onSurfaceFaint;
    final titleStyle = Theme.of(
      context,
    ).textTheme.labelSmall!.copyWith(color: faint);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  title.toUpperCase(),
                  style: titleStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (busy) ...[
                const SizedBox(width: PPSpacing.s2),
                Baseline(
                  baseline: _spinnerSize,
                  baselineType: TextBaseline.alphabetic,
                  child: PPSpinner(size: _spinnerSize, color: faint),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: PPSpacing.s2),
          Text(
            trailing!,
            style: PPTextStyles.monoS.copyWith(
              fontSize: _trailingSize,
              fontFeatures: ppTabularFigures,
              color: faint,
            ),
          ),
        ],
      ],
    );
  }
}
