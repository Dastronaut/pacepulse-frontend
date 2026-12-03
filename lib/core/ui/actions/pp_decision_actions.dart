import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../foundations/pp_icon.dart';
import '../foundations/pp_motion_utils.dart';
import '../foundations/pp_pressable.dart';
import 'pp_button.dart';

enum PPDecisionState { pending, accepted, declined }

/// Accept / decline pair that collapses to a result caption. The parent owns
/// [state]. Without [declineLabel] the decline is an icon-only 44 px box.
class PPDecisionActions extends StatelessWidget {
  const PPDecisionActions({
    super.key,
    required this.state,
    required this.acceptLabel,
    this.declineLabel,
    this.onAccept,
    this.onDecline,
    this.declineSemanticLabel = 'Decline',
    this.acceptedCaption,
    this.declinedCaption,
    this.alignment = AlignmentDirectional.topStart,
  });

  final PPDecisionState state;
  final String acceptLabel;
  final String? declineLabel;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final String declineSemanticLabel;
  final String? acceptedCaption;
  final String? declinedCaption;

  /// Where the caption sits against the fading actions. The default suits
  /// actions under text; trailing hosts in a centring Row pass
  /// [AlignmentDirectional.centerEnd].
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pp = theme.extension<PPColors>()!;

    Widget caption(String? text) => text == null
        ? const SizedBox.shrink()
        : Text(
            text,
            style: theme.textTheme.labelMedium!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          );

    final child = switch (state) {
      PPDecisionState.pending => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: PPSpacing.s2,
        children: [
          _hit(
            PPButton(
              label: acceptLabel,
              size: PPButtonSize.sm,
              onPressed: onAccept,
            ),
          ),
          if (declineLabel != null)
            _hit(
              PPButton(
                label: declineLabel!,
                variant: PPButtonVariant.ghost,
                size: PPButtonSize.sm,
                onPressed: onDecline,
              ),
            )
          else
            PPPressable(
              onPressed: onDecline,
              semanticLabel: declineSemanticLabel,
              child: SizedBox.square(
                key: const Key('pp_decision_icon_decline'),
                dimension: PPSpacing.tapMin,
                child: Center(
                  child: PPIcon(
                    PPIcons.x,
                    size: PPIconSize.s20,
                    color: pp.onSurfaceFaint,
                  ),
                ),
              ),
            ),
        ],
      ),
      PPDecisionState.accepted => caption(acceptedCaption),
      PPDecisionState.declined => caption(declinedCaption),
    };

    return AnimatedSwitcher(
      duration: ppReducedMotion(context) ? Duration.zero : PPMotion.base,
      // Outgoing children must not stay tappable while they fade. Every slot
      // is an IgnorePointer keyed like its entry, so a child that starts
      // fading out is updated in place rather than re-inflated. Toggling
      // back and forth within one fade repeats an entry key; only the newest
      // entry keeps it, so sibling keys stay unique.
      layoutBuilder: (current, previous) {
        final newest = <Key?, Widget>{
          for (final w in [...previous, ?current]) w.key: w,
        };
        return Stack(
          alignment: alignment,
          children: [
            for (final p in previous)
              IgnorePointer(
                key: identical(newest[p.key], p) ? p.key : null,
                child: p,
              ),
            if (current != null)
              IgnorePointer(key: current.key, ignoring: false, child: current),
          ],
        );
      },
      child: KeyedSubtree(key: ValueKey(state), child: child),
    );
  }

  Widget _hit(Widget button) => ConstrainedBox(
    constraints: const BoxConstraints(
      minWidth: PPSpacing.tapMin,
      minHeight: PPSpacing.tapMin,
    ),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: PPTapTarget(child: button),
    ),
  );
}
