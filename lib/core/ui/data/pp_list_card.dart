import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../foundations/pp_icon.dart';
import '../foundations/pp_pressable.dart';
import '../foundations/pp_skeleton.dart';

// Flow 3 Records/History + Flow 6 Health: card padding 14/16.
const double _cardPadV = 14;
// Flow 7 Inbox: 40 px dense tile.
const double _denseTile = 40;
// Flow 6 Health: placeholder ring (Health Connect), 20 px with a 2 px
// (PPBorders.strong) dashed stroke.
const double _placeholderRing = 20;
// CSS `dashed` defines no dash length; 3/3 approximates browser rendering.
const double _ringDash = 3;
const double _ringGap = 3;
// Flow 3 Records: gap between text lines.
const double _lineGap = 2;
// Flow 3 Records / Flow 6 Health: mono subtitle and detail are 12 px.
const double _monoSize = 12;
// Skeleton bar widths as a fraction of the text column; the subtitle and
// detail bars share one width.
const double _titleBarFactor = 0.6;
const double _subBarFactor = 0.4;

enum PPListCardTone { accent, neutral, placeholder }

/// Icon-tile list card: tile, title (+tag), subtitle, mono detail, and a
/// value / trailing widget / chevron. The whole card taps when [onTap] is set.
class PPListCard extends StatefulWidget {
  const PPListCard({
    super.key,
    this.icon,
    this.tone = PPListCardTone.neutral,
    required this.title,
    this.titleTag,
    this.subtitle,
    this.monoSubtitle = false,
    this.detail,
    this.value,
    this.accentValue = false,
    this.trailing,
    this.showChevron = false,
    this.onTap,
    this.dense = false,
  }) : assert(
         icon != null || tone == PPListCardTone.placeholder,
         'icon is required unless tone is placeholder',
       ),
       assert(
         value == null || trailing == null,
         'value and trailing are mutually exclusive',
       ),
       _skeleton = false,
       _hasSubtitle = true,
       _hasDetail = false;

  const PPListCard.skeleton({
    super.key,
    this._hasSubtitle = true,
    this._hasDetail = false,
    this.dense = false,
  }) : icon = null,
       tone = PPListCardTone.neutral,
       title = '',
       titleTag = null,
       subtitle = null,
       monoSubtitle = false,
       detail = null,
       value = null,
       accentValue = false,
       trailing = null,
       showChevron = false,
       onTap = null,
       _skeleton = true;

  final IconData? icon;
  final PPListCardTone tone;
  final String title;
  final Widget? titleTag;
  final String? subtitle;
  final bool monoSubtitle;
  final String? detail;
  final String? value;
  final bool accentValue;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;
  final bool dense;
  final bool _skeleton;
  final bool _hasSubtitle;
  final bool _hasDetail;

  @override
  State<PPListCard> createState() => _PPListCardState();
}

class _PPListCardState extends State<PPListCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pp = theme.extension<PPColors>()!;
    final dark = theme.brightness == Brightness.dark;
    final tileSize = widget.dense ? _denseTile : PPSpacing.tapMin;

    final body = AnimatedContainer(
      key: const Key('pp_list_card_box'),
      duration: PPMotion.instant,
      padding: const EdgeInsets.symmetric(
        vertical: _cardPadV,
        horizontal: PPSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: !_pressed
            ? scheme.surfaceContainerLow
            : dark
            ? scheme.surfaceContainerHigh
            : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(PPRadius.lg),
        boxShadow: dark ? null : pp.shadow1,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: PPSpacing.s3,
        children: [
          widget._skeleton
              ? PPSkeleton(
                  width: tileSize,
                  height: tileSize,
                  radius: PPRadius.md,
                )
              : _Tile(
                  icon: widget.icon,
                  tone: widget.tone,
                  size: tileSize,
                  dense: widget.dense,
                ),
          Expanded(
            child: widget._skeleton
                ? _skeletonColumn(context)
                : _textColumn(context),
          ),
          ..._trailing(context),
        ],
      ),
    );

    if (widget._skeleton || widget.onTap == null) return body;
    return PPPressable(
      onPressed: widget.onTap,
      onHighlightChanged: (v) => setState(() => _pressed = v),
      semanticLabel: widget.title,
      child: body,
    );
  }

  Widget _textColumn(BuildContext context) {
    final styles = _LineStyles.of(context, mono: widget.monoSubtitle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: _lineGap,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                widget.title,
                style: styles.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (widget.titleTag != null) ...[
              const SizedBox(width: PPSpacing.s2),
              widget.titleTag!,
            ],
          ],
        ),
        if (widget.subtitle != null)
          Text(
            widget.subtitle!,
            style: styles.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        if (widget.detail != null)
          Text(
            widget.detail!,
            style: styles.detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }

  Widget _skeletonColumn(BuildContext context) {
    final styles = _LineStyles.of(context, mono: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: _lineGap,
      children: [
        _bar(context, styles.title, _titleBarFactor),
        if (widget._hasSubtitle) _bar(context, styles.subtitle, _subBarFactor),
        if (widget._hasDetail) _bar(context, styles.detail, _subBarFactor),
      ],
    );
  }

  Widget _bar(BuildContext context, TextStyle style, double factor) {
    final painter = TextPainter(
      text: TextSpan(text: 'Ag', style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final h = painter.height;
    painter.dispose();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: factor,
        child: PPSkeleton(height: h),
      ),
    );
  }

  List<Widget> _trailing(BuildContext context) {
    if (widget._skeleton) return const [];
    final theme = Theme.of(context);
    final pp = theme.extension<PPColors>()!;
    if (widget.value != null) {
      return [
        Text(
          widget.value!,
          style: PPTextStyles.monoL.copyWith(
            fontWeight: FontWeight.w700,
            color: widget.accentValue
                ? pp.accentText
                : theme.colorScheme.onSurface,
          ),
        ),
      ];
    }
    if (widget.trailing != null) {
      return [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: PPSpacing.tapMin,
            minHeight: PPSpacing.tapMin,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: PPTapTarget(child: widget.trailing!),
          ),
        ),
      ];
    }
    if (widget.showChevron) {
      return [
        PPIcon(
          PPIcons.chevronRight,
          size: PPIconSize.s20,
          color: pp.onSurfaceFaint,
        ),
      ];
    }
    return const [];
  }
}

/// Text styles shared by the real card and its skeleton so line heights match.
class _LineStyles {
  _LineStyles(this.title, this.subtitle, this.detail);

  factory _LineStyles.of(BuildContext context, {required bool mono}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pp = theme.extension<PPColors>()!;
    final monoStyle = PPTextStyles.monoS.copyWith(
      fontSize: _monoSize,
      color: scheme.onSurfaceVariant,
    );
    return _LineStyles(
      theme.textTheme.bodyMedium!.copyWith(
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      mono
          ? monoStyle
          : theme.textTheme.labelMedium!.copyWith(color: pp.onSurfaceFaint),
      monoStyle,
    );
  }

  final TextStyle title;
  final TextStyle subtitle;
  final TextStyle detail;
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.tone,
    required this.size,
    required this.dense,
  });

  final IconData? icon;
  final PPListCardTone tone;
  final double size;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pp = theme.extension<PPColors>()!;
    final dark = theme.brightness == Brightness.dark;
    final neutralFill = dark
        ? scheme.surfaceContainerHigh
        : scheme.surfaceContainer;

    final (fill, glyph) = switch (tone) {
      PPListCardTone.accent => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      PPListCardTone.neutral => (neutralFill, pp.accentText),
      PPListCardTone.placeholder => (neutralFill, scheme.outline),
    };

    return Container(
      key: const Key('pp_list_card_tile'),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(PPRadius.md),
      ),
      alignment: Alignment.center,
      child: tone == PPListCardTone.placeholder
          ? CustomPaint(
              size: const Size.square(_placeholderRing),
              painter: _DashedRingPainter(glyph),
            )
          : PPIcon(
              icon!,
              size: dense ? PPIconSize.s20 : PPIconSize.s24,
              color: glyph,
            ),
    );
  }
}

class _DashedRingPainter extends CustomPainter {
  _DashedRingPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = PPBorders.strong;
    final r = (size.width - PPBorders.strong) / 2;
    final circle = Path()
      ..addOval(Rect.fromCircle(center: size.center(Offset.zero), radius: r));
    for (final m in circle.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += _ringDash + _ringGap) {
        canvas.drawPath(
          m.extractPath(d, math.min(d + _ringDash, m.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter old) => old.color != color;
}
