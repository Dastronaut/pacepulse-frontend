import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../theme/theme.dart';

/// Universal press affordance from the design system's interaction spec
/// (D1 sheet: "Press: scale 0.97, --duration-instant + --ease-standard",
/// no ripple). The 0.97 scale factor is design-specified geometry with no
/// CSS custom property (human ruling 2026-08-03: spec literals with
/// documented provenance). Guarantees a >=44px hit target via
/// [PPTapTarget].
class PPPressable extends StatefulWidget {
  const PPPressable({
    super.key,
    required this.child,
    this.onPressed,
    this.onLongPress,
    this.onLongPressStart,
    this.onLongPressEnd,
    this.onLongPressCancel,
    this.enabled = true,
    this.semanticLabel,
    this.onHighlightChanged,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;

  /// Press-and-hold begin/end/cancel, for hold-to-repeat controls. Callers
  /// passing none of the three are unaffected. Opting in adds a long-press
  /// recognizer: the press scale and highlight last through an accepted hold
  /// until release or cancel, and a long-press semantics action is exposed.
  /// A pointer cancel after acceptance (e.g. a route push mid-hold) fires
  /// [onLongPressCancel], never [onLongPressEnd].
  final VoidCallback? onLongPressStart;
  final VoidCallback? onLongPressEnd;
  final VoidCallback? onLongPressCancel;
  final bool enabled;
  final String? semanticLabel;

  /// Fires true on tap-down, false on up/cancel or when disabled mid-press —
  /// lets composites (workout card, chips) swap fills while pressed without
  /// owning gesture state themselves.
  final ValueChanged<bool>? onHighlightChanged;

  @override
  State<PPPressable> createState() => _PPPressableState();
}

class _PPPressableState extends State<PPPressable> {
  // Tracked apart because accepting a hold cancels the tap; the press shows
  // while either is down, whichever callback lands first.
  bool _tapDown = false;
  bool _holdDown = false;

  bool get _down => _tapDown || _holdDown;

  bool get _interactive =>
      widget.enabled &&
      (widget.onPressed != null || widget.onLongPress != null);

  bool get _holds => widget.enabled && widget.onLongPressStart != null;

  void _update({bool? tap, bool? hold}) {
    final nextTap = tap ?? _tapDown;
    final nextHold = hold ?? _holdDown;
    if (nextTap == _tapDown && nextHold == _holdDown) return;
    final was = _down;
    setState(() {
      _tapDown = nextTap;
      _holdDown = nextHold;
    });
    if (_down != was) widget.onHighlightChanged?.call(_down);
  }

  @override
  void didUpdateWidget(PPPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Losing a recognizer mid-press disposes it during this build, and its
    // cancel callback then lands in _update. Clear the flag it owned first so
    // that call is a no-op, and tell the owner after the frame.
    final was = _down;
    if (!_interactive) _tapDown = false;
    if (!_holds) _holdDown = false;
    if (was && !_down) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_down) widget.onHighlightChanged?.call(false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Captured now: a recognizer disposed mid-build still holds these.
    final PPPressable(:onLongPressStart, :onLongPressEnd, :onLongPressCancel) =
        widget;
    return PPTapTarget(
      child: Semantics(
        // Material convention: a disabled control keeps its button role
        // (button:true) and reports enabled:false separately — reporting
        // button:false on disable drops the role entirely, which reads to
        // screen readers as "not a control" rather than "a disabled
        // control" (final-review finding #2).
        button: widget.onPressed != null || widget.onLongPress != null,
        enabled: widget.enabled,
        label: widget.semanticLabel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _interactive ? (_) => _update(tap: true) : null,
          onTapCancel: _interactive ? () => _update(tap: false) : null,
          onTapUp: _interactive ? (_) => _update(tap: false) : null,
          onTap: widget.enabled ? widget.onPressed : null,
          onLongPress: widget.enabled ? widget.onLongPress : null,
          onLongPressStart: _holds
              ? (_) {
                  _update(hold: true);
                  onLongPressStart!();
                }
              : null,
          onLongPressEnd: _holds || (widget.enabled && onLongPressEnd != null)
              ? (_) {
                  _update(hold: false);
                  onLongPressEnd?.call();
                }
              : null,
          onLongPressCancel:
              _holds || (widget.enabled && onLongPressCancel != null)
                  ? () {
                      _update(hold: false);
                      onLongPressCancel?.call();
                    }
                  : null,
          child: AnimatedScale(
            scale: _down ? 0.97 : 1.0,
            duration: PPMotion.instant,
            curve: PPMotion.standard,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Inflates the hit-test area to at least [minSize] square without
/// affecting layout — small visuals (chips, dots) stay small but remain
/// tappable per the 44px rule.
///
/// Must be the outermost render object of the subtree it protects: Flutter's
/// default [RenderBox.hitTest] gates descent into children by its own
/// [RenderBox.size] before any child hit test runs, so a custom hit-test
/// override buried under other proxy boxes (e.g. a `Semantics` or
/// `GestureDetector` ancestor) would never be reached for points outside
/// that ancestor's (equally small) size. Putting the inflated hit test at
/// the top — with the same clamp-to-center forwarding trick Material's
/// `_RenderInputPadding` (used by `IconButton`) uses for out-of-bounds
/// points — is the only place a wider catch area can take effect without
/// growing the actual layout box.
class PPTapTarget extends SingleChildRenderObjectWidget {
  const PPTapTarget({
    super.key,
    this.minSize = PPSpacing.tapMin,
    required Widget super.child,
  });

  final double minSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderPPTapTarget(minSize);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderPPTapTarget renderObject,
  ) {
    renderObject.minSize = minSize;
  }
}

class RenderPPTapTarget extends RenderProxyBox {
  RenderPPTapTarget(this._minSize);

  double _minSize;
  double get minSize => _minSize;
  set minSize(double value) {
    if (value != _minSize) {
      _minSize = value;
      markNeedsLayout();
    }
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (size.contains(position)) {
      return super.hitTest(result, position: position);
    }
    final expanded = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width < _minSize ? _minSize : size.width,
      height: size.height < _minSize ? _minSize : size.height,
    );
    if (!expanded.contains(position)) return false;
    // Point is in the inflated zone but outside the actual box: clamp it to
    // the box's center and forward, the way Material's _RenderInputPadding
    // does — the child subtree (Semantics > GestureDetector > ...) then
    // sees a position inside its own bounds.
    final center = size.center(Offset.zero);
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(center),
      position: center,
      hitTest: (BoxHitTestResult result, Offset position) =>
          super.hitTest(result, position: center),
    );
  }
}
