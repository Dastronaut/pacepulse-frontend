import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../foundations/pp_motion_utils.dart';
import '../foundations/pp_pressable.dart';

/// D1-C2: 52×32 pill, 24px knob inset 4 (human ruling 2026-08-03: spec literals with documented provenance).
/// Also draws the Flow 3 filter sheet "Only personal records" toggle (same geometry).
/// With [onChanged] null it is the bare visual; the owner (e.g. PPSettingsRow) handles tap and semantics.
class PPToggle extends StatelessWidget {
  const PPToggle({
    super.key,
    required this.value,
    this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final duration = ppReducedMotion(context) ? Duration.zero : PPMotion.fast;
    final visual = AnimatedContainer(
      key: const Key('pp_toggle_track'),
      duration: duration,
      curve: PPMotion.standard,
      width: 52,
      height: 32,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: value ? scheme.primary : scheme.outline,
        borderRadius: BorderRadius.circular(PPRadius.pill),
      ),
      child: AnimatedAlign(
        duration: duration,
        curve: PPMotion.standard,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: value ? scheme.onPrimary : scheme.onSurfaceVariant,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
    if (onChanged == null) return visual;
    // A real 44 px box (not PPTapTarget inflation alone): a shorter ancestor such as a 32 px Row rejects the hit first. toggled stays inside the pressable for the same reason.
    return PPPressable(
      onPressed: () => onChanged!(!value),
      semanticLabel: semanticLabel,
      child: Semantics(
        toggled: value,
        child: SizedBox(
          height: PPSpacing.tapMin,
          child: Center(widthFactor: 1, child: visual),
        ),
      ),
    );
  }
}
