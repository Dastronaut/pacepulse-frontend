import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../actions/pp_button.dart';
import '../actions/pp_icon_button.dart';
import '../foundations/pp_icon.dart';
import '../foundations/pp_pressable.dart';

// Flow 4 Lobby: code letter-spacing 0.08em.
const double _codeTrackingEm = 0.08;
// Flow 4 Lobby: gap between the code and the copy button, 10 px.
const double _codeGap = 10;

/// Shareable invite code with optional in-card title and copy affordance
/// (Lobby draws both; Add friend draws neither) and a full-width share button.
class PPInviteCodeCard extends StatelessWidget {
  const PPInviteCodeCard({
    super.key,
    required this.code,
    this.title,
    this.onCopy,
    this.copySemanticLabel = 'Copy code',
    required this.shareLabel,
    this.onShare,
  });

  final String code;
  final String? title;
  final VoidCallback? onCopy;
  final String copySemanticLabel;
  final String shareLabel;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pp = theme.extension<PPColors>()!;
    final dark = theme.brightness == Brightness.dark;

    final codeText = Text(
      code,
      style: PPTextStyles.monoL.copyWith(
        fontWeight: FontWeight.w700,
        fontFeatures: ppTabularFigures,
        color: scheme.onSurface,
        letterSpacing: _codeTrackingEm * PPTextStyles.monoL.fontSize!,
      ),
    );

    return Container(
      key: const Key('pp_invite_code_card_box'),
      padding: const EdgeInsets.all(PPSpacing.s5),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(PPRadius.lg),
        boxShadow: dark ? null : pp.shadow1,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: PPSpacing.s3,
        children: [
          if (title != null)
            Text(
              title!.toUpperCase(),
              style: theme.textTheme.labelSmall!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: _codeGap,
            children: [
              // The pressable stays the Row's child: a text-high FittedBox
              // above its PPTapTarget would reject the 44 px hits first.
              if (onCopy != null)
                Flexible(
                  child: PPPressable(
                    onPressed: onCopy,
                    semanticLabel: copySemanticLabel,
                    child: FittedBox(fit: BoxFit.scaleDown, child: codeText),
                  ),
                )
              else
                Flexible(
                  child: FittedBox(fit: BoxFit.scaleDown, child: codeText),
                ),
              if (onCopy != null)
                PPIconButton(
                  icon: PPIcons.copy,
                  style: PPIconButtonStyle.tonalAccent,
                  onPressed: onCopy,
                  semanticLabel: copySemanticLabel,
                ),
            ],
          ),
          PPButton(
            label: shareLabel,
            variant: PPButtonVariant.secondary,
            fullWidth: true,
            onPressed: onShare,
          ),
        ],
      ),
    );
  }
}
