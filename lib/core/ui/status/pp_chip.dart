import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../foundations/pp_icon.dart';
import '../foundations/pp_live_dot.dart';
import '../foundations/pp_pressable.dart';

enum PPChipVariant {
  live,
  pr,
  streak,
  premium,
  success,
  error,
  warning,
  neutral,
  newItem,
  notSynced,
  hrZone,
}

enum PPChipShape { pill, tag }

/// Status pill (D1-E1): overline type tracked +0.14em, pad 5/12, 14px
/// leading icon slot, streak label mono 12 w700 — all design-specified
/// geometry from the D1 sheet with no CSS custom property (human ruling
/// 2026-08-03: spec literals with documented provenance).
///
/// Flow-sheet literals for the variants added after D1 (per-variant geometry
/// follows each flow sheet, not D1-E1's 5/12):
/// - warning: Flow 2 "Paused", pad 5/14.
/// - neutral: Flow 4 Challenges "Sun 9:00", pad 4/12.
/// - newItem: Flow 3 Records "New", 10px / 0.06em (0.6), pad 2/8.
/// - notSynced: Flow 1 offline card, no container, cloud-off 14px, gap 4.
/// - hrZone: Flow 2 live gym "Zone 4 · threshold", pad 4/14, label case kept.
class PPChip extends StatelessWidget {
  const PPChip({
    super.key,
    required this.label,
    this.variant = PPChipVariant.pr,
    this.shape = PPChipShape.pill,
    this.onTap,
    this.icon,
  }) : zone = null;

  const PPChip.hrZone({
    super.key,
    required int this.zone,
    required this.label,
    this.onTap,
  }) : assert(zone >= 1 && zone <= 5),
       variant = PPChipVariant.hrZone,
       shape = PPChipShape.pill,
       icon = null;

  final String label;
  final PPChipVariant variant;
  /// Ignored by the newItem, notSynced, hrZone, warning and neutral variants: they always draw a pill.
  final PPChipShape shape;
  final VoidCallback? onTap;
  /// Drawn only by the warning and neutral variants.
  final IconData? icon;
  final int? zone;

  @override
  Widget build(BuildContext context) {
    assert(variant != PPChipVariant.hrZone || zone != null);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pp = theme.extension<PPColors>()!;
    final dark = theme.brightness == Brightness.dark;

    Color? bg;
    Color fg;
    BoxBorder? border;
    Widget? leading;
    TextStyle style = theme.textTheme.labelSmall!;
    switch (variant) {
      case PPChipVariant.live:
        bg = scheme.primaryContainer;
        fg = scheme.onPrimaryContainer;
        leading = const PPLiveDot();
      case PPChipVariant.pr:
        bg = scheme.primaryContainer;
        fg = scheme.onPrimaryContainer;
      case PPChipVariant.streak:
        bg = dark ? scheme.surfaceContainerHigh : scheme.surface;
        fg = scheme.onSurface;
        if (!dark) {
          border = Border.all(
              color: scheme.outlineVariant, width: PPBorders.hairline);
        }
        leading = PPIcon(PPIcons.flame,
            size: PPIconSize.s20, color: pp.accentText);
        style = PPTextStyles.monoS.copyWith(fontSize: 12,
            fontWeight: FontWeight.w700);
      case PPChipVariant.premium:
        fg = scheme.onSurface;
        border =
            Border.all(color: scheme.outline, width: PPBorders.hairline);
        leading = PPIcon(PPIcons.crown,
            size: PPIconSize.s20, color: pp.accentText);
      case PPChipVariant.success:
        bg = pp.successContainer;
        fg = pp.onSuccessContainer;
      case PPChipVariant.error:
        bg = scheme.errorContainer;
        fg = scheme.onErrorContainer;
      case PPChipVariant.warning:
      case PPChipVariant.neutral:
      case PPChipVariant.newItem:
      case PPChipVariant.notSynced:
      case PPChipVariant.hrZone:
        return _wrapTap(_buildExtended(theme, scheme, pp, dark));
    }

    final chip = Container(
      key: const Key('pp_chip_box'),
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
      decoration: BoxDecoration(
        color: bg,
        border: border,
        borderRadius: BorderRadius.circular(
            shape == PPChipShape.pill ? PPRadius.pill : PPRadius.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            SizedBox(height: 14, width: 14, child: FittedBox(child: leading)),
            const SizedBox(width: 6),
          ],
          Text(label.toUpperCase(), style: style.copyWith(color: fg)),
        ],
      ),
    );

    return _wrapTap(chip);
  }

  Widget _wrapTap(Widget chip) {
    if (onTap == null) return chip;
    return PPPressable(onPressed: onTap, semanticLabel: label, child: chip);
  }

  Widget _buildExtended(
    ThemeData theme,
    ColorScheme scheme,
    PPColors pp,
    bool dark,
  ) {
    final tabular = ppTabularFigures;
    final Color fg;
    Color? bg;
    EdgeInsets padding;
    TextStyle style;
    var upper = false;
    Widget? leading;
    switch (variant) {
      case PPChipVariant.warning:
        bg = pp.warningContainer;
        fg = pp.onWarningContainer;
        padding = const EdgeInsets.symmetric(vertical: 5, horizontal: 14);
        style = theme.textTheme.labelSmall!;
        upper = true;
      case PPChipVariant.neutral:
        bg = dark ? scheme.surfaceContainerHigh : scheme.surfaceContainer;
        fg = scheme.onSurfaceVariant;
        padding = const EdgeInsets.symmetric(vertical: 4, horizontal: 12);
        style = theme.textTheme.labelSmall!;
        upper = true;
      case PPChipVariant.newItem:
        bg = scheme.primary;
        fg = scheme.onPrimary;
        padding = const EdgeInsets.symmetric(vertical: 2, horizontal: 8);
        style = theme.textTheme.labelMedium!.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        );
        upper = true;
      case PPChipVariant.notSynced:
        fg = pp.onSurfaceFaint;
        padding = EdgeInsets.zero;
        style = theme.textTheme.labelMedium!;
        leading = PPIcon(PPIcons.cloudOff, size: PPIconSize.s20, color: fg);
      case PPChipVariant.hrZone:
        bg = pp.hrZones[zone! - 1];
        fg = pp.onHrZones[zone! - 1];
        padding = const EdgeInsets.symmetric(vertical: 4, horizontal: 14);
        style = theme.textTheme.labelMedium!.copyWith(
          fontWeight: FontWeight.w700,
        );
      default:
        throw StateError('not an extended variant: $variant');
    }
    if (icon != null &&
        (variant == PPChipVariant.warning ||
            variant == PPChipVariant.neutral)) {
      leading = PPIcon(icon!, size: PPIconSize.s20, color: fg);
    }

    final gap = variant == PPChipVariant.notSynced ? 4.0 : 6.0;
    final boxless = variant == PPChipVariant.notSynced;
    final row = Row(
      key: boxless ? const Key('pp_chip_box') : null,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[
          SizedBox(height: 14, width: 14, child: FittedBox(child: leading)),
          SizedBox(width: gap),
        ],
        Text(
          upper ? label.toUpperCase() : label,
          style: style.copyWith(color: fg, fontFeatures: tabular),
        ),
      ],
    );
    if (boxless) return row;
    return Container(
      key: const Key('pp_chip_box'),
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(PPRadius.pill),
      ),
      child: row,
    );
  }
}
