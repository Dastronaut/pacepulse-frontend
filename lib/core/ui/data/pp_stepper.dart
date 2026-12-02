import 'dart:async';

import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../foundations/pp_icon.dart';
import '../foundations/pp_pressable.dart';

const double _unitFontSize = 22;
const double _captionGap = 14;

class PPStepper extends StatelessWidget {
  const PPStepper({
    super.key,
    required this.valueLabel,
    required this.unit,
    this.onDecrement,
    this.onIncrement,
    this.caption,
    this.decrementSemanticLabel = 'Decrease',
    this.incrementSemanticLabel = 'Increase',
    this.holdToRepeat = false,
  });

  final String valueLabel;
  final String unit;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final String? caption;
  final String decrementSemanticLabel;
  final String incrementSemanticLabel;
  /// Flow 2 pre-start rail: "hold = repeat at --duration-fast"; Flow 4 Create
  /// uses a stepper like the Flow 2 goal. Callbacks must clamp: the repeat
  /// stops at the first tick that sees a null callback.
  final bool holdToRepeat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pp = theme.extension<PPColors>()!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Circle(
              key: const Key('pp_stepper_minus'),
              icon: PPIcons.minus,
              onPressed: onDecrement,
              semanticLabel: decrementSemanticLabel,
              holdToRepeat: holdToRepeat,
            ),
            const SizedBox(width: PPSpacing.s5),
            Text.rich(
              key: const Key('pp_stepper_value'),
              TextSpan(
                text: valueLabel,
                children: [
                  TextSpan(
                    text: unit,
                    style: theme.textTheme.bodyMedium!.copyWith(
                      fontSize: _unitFontSize,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              style: theme.textTheme.displayMedium!.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(width: PPSpacing.s5),
            _Circle(
              key: const Key('pp_stepper_plus'),
              icon: PPIcons.plus,
              onPressed: onIncrement,
              semanticLabel: incrementSemanticLabel,
              holdToRepeat: holdToRepeat,
            ),
          ],
        ),
        if (caption != null) ...[
          const SizedBox(height: _captionGap),
          Text(
            caption!,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium!.copyWith(
              color: pp.onSurfaceFaint,
            ),
          ),
        ],
      ],
    );
  }
}

class _Circle extends StatefulWidget {
  const _Circle({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    required this.holdToRepeat,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final bool holdToRepeat;

  @override
  State<_Circle> createState() => _CircleState();
}

class _CircleState extends State<_Circle> {
  Timer? _repeat;

  void _startHold() {
    widget.onPressed?.call();
    _repeat?.cancel();
    _repeat = Timer.periodic(PPMotion.fast, (_) {
      // Re-read each tick: the callback turns null at a bound mid-hold.
      final cb = widget.onPressed;
      if (cb == null || !widget.holdToRepeat) return _endHold();
      cb();
    });
  }

  void _endHold() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _repeat?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icon = widget.icon;
    final onPressed = widget.onPressed;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final enabled = onPressed != null;

    return PPPressable(
      enabled: enabled,
      onPressed: onPressed,
      onLongPressStart: widget.holdToRepeat ? _startHold : null,
      onLongPressEnd: widget.holdToRepeat ? _endHold : null,
      onLongPressCancel: widget.holdToRepeat ? _endHold : null,
      semanticLabel: widget.semanticLabel,
      child: Container(
        width: PPSpacing.tapMin,
        height: PPSpacing.tapMin,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: dark ? scheme.surfaceContainerHigh : scheme.surfaceContainer,
          border: dark
              ? null
              : Border.all(
                  color: scheme.outlineVariant,
                  width: PPBorders.hairline,
                ),
        ),
        child: PPIcon(
          icon,
          size: PPIconSize.s20,
          color: enabled
              ? scheme.onSurface
              : theme.extension<PPColors>()!.onSurfaceDisabled,
        ),
      ),
    );
  }
}
