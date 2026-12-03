import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../foundations/pp_icon.dart';
import '../foundations/pp_pressable.dart';
import '../foundations/pp_skeleton.dart';
import 'pp_avatar.dart';

// Flow 4 Lobby: gap between the name and its tag ("You" + crown).
const double _tagGap = 6;
// Flow 7 Friends: 13 px streak flame beside the mono subtitle.
const double _subIcon = 13;
// Flow 7 Friends: mono-s subtitle is drawn at 11 px.
const double _subSize = 11;
// Flow 4 Lobby (Create's 52 px rows snap here): bare grouped row height.
const double _bareRowHeight = 56;
// Flow 7 Friends: card padding is 12 vertical / 16 horizontal.
const double _cardPadV = PPSpacing.s3;
// Skeleton bar widths as a fraction of the text column.
const double _nameBarFactor = 0.5;
const double _subBarFactor = 0.35;

/// Shared person row: avatar, name (+tag), mono subtitle and a trailing action.
/// [carded] draws a standalone card; bare rows sit in a grouped parent that
/// supplies the side padding.
class PPPersonRow extends StatelessWidget {
  const PPPersonRow({
    super.key,
    required this.name,
    required this.initials,
    this.avatarSize = PPAvatarSize.s44,
    this.avatarTone = PPAvatarTone.standard,
    this.strongName = true,
    this.nameTag,
    this.subtitle,
    this.subtitleIcon,
    this.trailing,
    this.onTap,
    this.carded = false,
  }) : _skeleton = false,
       _hasSubtitle = true;

  const PPPersonRow.skeleton({
    super.key,
    this.avatarSize = PPAvatarSize.s44,
    this._hasSubtitle = true,
    this.carded = false,
  }) : name = '',
       initials = '',
       avatarTone = PPAvatarTone.standard,
       strongName = true,
       nameTag = null,
       subtitle = null,
       subtitleIcon = null,
       trailing = null,
       onTap = null,
       _skeleton = true;

  final String name;
  final String initials;
  final PPAvatarSize avatarSize;
  final PPAvatarTone avatarTone;
  final bool strongName;
  final Widget? nameTag;
  final String? subtitle;
  final IconData? subtitleIcon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool carded;
  final bool _skeleton;
  final bool _hasSubtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pp = theme.extension<PPColors>()!;
    final dark = theme.brightness == Brightness.dark;
    final nameStyle = theme.textTheme.bodyMedium!.copyWith(
      fontWeight: strongName ? FontWeight.w600 : FontWeight.w400,
      color: scheme.onSurface,
    );
    final subStyle = PPTextStyles.monoS.copyWith(
      fontSize: _subSize,
      fontFeatures: ppTabularFigures,
      color: scheme.onSurfaceVariant,
    );

    final row = Row(
      spacing: PPSpacing.s3,
      children: [
        if (_skeleton)
          PPSkeleton(
            width: avatarSize.dp,
            height: avatarSize.dp,
            radius: avatarSize.dp / 2,
          )
        else
          // The name already says who this is; initials would repeat it.
          ExcludeSemantics(
            child: PPAvatar(
              initials: initials,
              size: avatarSize,
              tone: avatarTone,
            ),
          ),
        Expanded(
          child: _skeleton
              ? _skeletonColumn(nameStyle, subStyle)
              : _textColumn(nameStyle, subStyle, pp),
        ),
        if (trailing != null)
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
      ],
    );

    final body = carded
        ? Container(
            key: const Key('pp_person_row_box'),
            padding: const EdgeInsets.symmetric(
              vertical: _cardPadV,
              horizontal: PPSpacing.s4,
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(PPRadius.lg),
              boxShadow: dark ? null : pp.shadow1,
            ),
            child: row,
          )
        : ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _bareRowHeight),
            child: row,
          );

    if (onTap == null) return body;
    return PPPressable(onPressed: onTap, semanticLabel: name, child: body);
  }

  Widget _textColumn(TextStyle nameStyle, TextStyle subStyle, PPColors pp) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                name,
                style: nameStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (nameTag != null) ...[const SizedBox(width: _tagGap), nameTag!],
          ],
        ),
        if (subtitle != null)
          Row(
            spacing: PPSpacing.s1,
            children: [
              if (subtitleIcon != null)
                SizedBox.square(
                  key: const Key('pp_person_row_sub_icon'),
                  dimension: _subIcon,
                  child: FittedBox(
                    child: PPIcon(
                      subtitleIcon!,
                      size: PPIconSize.s20,
                      color: pp.accentText,
                    ),
                  ),
                ),
              Flexible(
                child: Text(
                  subtitle!,
                  style: subStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _skeletonColumn(TextStyle nameStyle, TextStyle subStyle) {
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _SkeletonLine(style: nameStyle, widthFactor: _nameBarFactor),
          if (_hasSubtitle)
            _SkeletonLine(style: subStyle, widthFactor: _subBarFactor),
        ],
      ),
    );
  }
}

/// A skeleton bar laid out at exactly the height of a real text line: an
/// invisible single-line [Text] in [style] sets the height.
class _SkeletonLine extends StatelessWidget {
  const _SkeletonLine({required this.style, required this.widthFactor});

  final TextStyle style;
  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: widthFactor,
        child: Stack(
          children: [
            Text(' ', style: style.copyWith(color: Colors.transparent)),
            const Positioned.fill(child: PPSkeleton()),
          ],
        ),
      ),
    );
  }
}
