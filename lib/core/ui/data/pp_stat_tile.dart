import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../foundations/pp_icon.dart';
import '../foundations/pp_pressable.dart';

enum PPStatTone { positive, negative, neutral, loss }

enum PPStatTileSurface { nested, standalone }

// Flow 2 Summary / Flow 3 Stats overview (standalone tile): gap 2, mono-s 11 px trend.
const double _standaloneGap = 2;
const double _standaloneSubSize = 11;

/// Dashboard stat tile. Nested (default) lives INSIDE cards; background role
/// split: dark surfaceContainerHigh / light surfaceContainer (D1-B3; human
/// ruling 2026-08-03: spec literals with documented provenance). Standalone
/// is a card-level tile on surfaceContainerLow, shadow1 in light only.
class PPStatTile extends StatelessWidget {
  const PPStatTile({
    super.key,
    this.icon,
    required this.label,
    required this.value,
    this.unit,
    this.sub,
    this.subTone = PPStatTone.neutral,
    this.onTap,
    this.surface = PPStatTileSurface.nested,
    this.accentValue = false,
  });

  final IconData? icon;
  final String label;
  final String value;
  final String? unit;
  final String? sub;
  final PPStatTone subTone;
  final VoidCallback? onTap;
  final PPStatTileSurface surface;
  final bool accentValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pp = theme.extension<PPColors>()!;
    final dark = theme.brightness == Brightness.dark;
    final standalone = surface == PPStatTileSurface.standalone;

    final valueRow = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(value,
            style: (standalone
                    ? theme.textTheme.headlineMedium!
                    : theme.textTheme.headlineSmall!)
                .copyWith(
              fontFeatures: ppTabularFigures,
              color: accentValue ? pp.accentText : null,
            )),
        if (unit != null) ...[
          const SizedBox(width: PPSpacing.s1),
          Text(unit!,
              style: theme.textTheme.labelMedium!
                  .copyWith(color: pp.onSurfaceFaint)),
        ],
      ],
    );

    final tile = Container(
      key: const Key('pp_stat_tile_box'),
      padding: standalone
          ? const EdgeInsets.symmetric(
              vertical: PPSpacing.s3, horizontal: PPSpacing.s4)
          : const EdgeInsets.all(PPSpacing.s4),
      decoration: BoxDecoration(
        color: standalone
            ? scheme.surfaceContainerLow
            : dark
                ? scheme.surfaceContainerHigh
                : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(PPRadius.md),
        boxShadow: standalone && !dark ? pp.shadow1 : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            PPIcon(icon!, size: PPIconSize.s20, color: pp.accentText),
            const SizedBox(height: PPSpacing.s2),
          ],
          Text(label,
              style: theme.textTheme.labelMedium!
                  .copyWith(color: scheme.onSurfaceVariant)),
          SizedBox(height: standalone ? _standaloneGap : PPSpacing.s1),
          if (standalone)
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: valueRow,
            )
          else
            valueRow,
          if (sub != null) ...[
            SizedBox(height: standalone ? _standaloneGap : PPSpacing.s1),
            Text(
              sub!,
              key: const Key('pp_stat_tile_sub'),
              style: (standalone
                      ? PPTextStyles.monoS
                          .copyWith(fontSize: _standaloneSubSize)
                      : theme.textTheme.labelMedium!)
                  .copyWith(
                color: switch (subTone) {
                  PPStatTone.positive => pp.success,
                  PPStatTone.negative => pp.warning,
                  PPStatTone.neutral => pp.onSurfaceFaint,
                  PPStatTone.loss => scheme.error,
                },
                fontFeatures: ppTabularFigures,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return tile;
    return PPPressable(onPressed: onTap, semanticLabel: label, child: tile);
  }
}
