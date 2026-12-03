import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../foundations/pp_pressable.dart';

// Flow 3 workout detail (plain): gap between stat cells, 6 px.
const double _plainGap = 6;
// Flow 3 detail / Flow 4 live race / Flow 6 Profile: label-to-value gap, 2 px.
const double _cellGap = 2;

class PPStatStripItem {
  const PPStatStripItem({
    required this.label,
    required this.value,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool accent;
}

/// plain: Flow 3 detail; docked: Flow 4 live race; profile: Flow 6 Profile.
enum PPStatStripStyle { plain, docked, profile }

/// Row of equal-width label/value cells. [trailing] is docked-only.
class PPStatStrip extends StatelessWidget {
  const PPStatStrip({
    super.key,
    required this.items,
    this.style = PPStatStripStyle.plain,
    this.trailing,
  }) : assert(
         trailing == null || style == PPStatStripStyle.docked,
         'trailing is only supported by the docked style',
       );

  final List<PPStatStripItem> items;
  final PPStatStripStyle style;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pp = theme.extension<PPColors>()!;
    final text = theme.textTheme;
    final dark = theme.brightness == Brightness.dark;

    final (labelStyle, valueStyle) = switch (style) {
      PPStatStripStyle.plain => (
        text.labelMedium!.copyWith(color: pp.onSurfaceFaint),
        PPTextStyles.monoM.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      PPStatStripStyle.docked => (
        text.labelSmall!.copyWith(color: scheme.onSurfaceVariant),
        PPTextStyles.monoM.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      PPStatStripStyle.profile => (
        text.labelMedium!.copyWith(color: pp.onSurfaceFaint),
        text.headlineSmall!.copyWith(
          fontFeatures: ppTabularFigures,
          color: scheme.onSurface,
        ),
      ),
    };
    final labelFirst = style != PPStatStripStyle.profile;
    const cellAlignment = Alignment.center;

    Widget cell(PPStatStripItem item) {
      final label = Text(
        style == PPStatStripStyle.docked
            ? item.label.toUpperCase()
            : item.label,
        style: labelStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
      // Values scale down instead of ellipsizing (PPStatTile precedent).
      final value = FittedBox(
        fit: BoxFit.scaleDown,
        alignment: cellAlignment,
        child: Text(
          item.value,
          style: item.accent
              ? valueStyle.copyWith(color: pp.accentText)
              : valueStyle,
          maxLines: 1,
        ),
      );
      // One node per cell, so a screen reader pairs each label with its value.
      return Expanded(
        child: MergeSemantics(
          child: Align(
            key: const Key('pp_stat_strip_cell'),
            alignment: cellAlignment,
            heightFactor: 1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: _cellGap,
              children: labelFirst ? [label, value] : [value, label],
            ),
          ),
        ),
      );
    }

    final cells = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0 && style == PPStatStripStyle.profile) {
        cells.add(
          Container(
            key: ValueKey('pp_stat_strip_divider_$i'),
            width: PPBorders.hairline,
            color: scheme.outlineVariant,
          ),
        );
      }
      cells.add(cell(items[i]));
    }
    if (trailing != null) {
      cells.add(
        ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: PPSpacing.tapMin,
            minHeight: PPSpacing.tapMin,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: PPTapTarget(child: trailing!),
          ),
        ),
      );
    }

    final row = Row(
      crossAxisAlignment: style == PPStatStripStyle.profile
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      spacing: switch (style) {
        PPStatStripStyle.plain => _plainGap,
        PPStatStripStyle.docked => PPSpacing.s2,
        PPStatStripStyle.profile => 0,
      },
      children: cells,
    );

    return switch (style) {
      PPStatStripStyle.plain => row,
      PPStatStripStyle.docked => _box(
        color: dark ? scheme.surfaceContainerHigh : scheme.surfaceContainerLow,
        shadow: dark ? null : pp.shadow2,
        child: row,
      ),
      PPStatStripStyle.profile => _box(
        color: scheme.surfaceContainerLow,
        shadow: dark ? null : pp.shadow1,
        child: IntrinsicHeight(child: row),
      ),
    };
  }

  Widget _box({
    required Color color,
    required List<BoxShadow>? shadow,
    required Widget child,
  }) => Container(
    key: const Key('pp_stat_strip_box'),
    padding: const EdgeInsets.all(PPSpacing.s4),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(PPRadius.lg),
      boxShadow: shadow,
    ),
    child: child,
  );
}
