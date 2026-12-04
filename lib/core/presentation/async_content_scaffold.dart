import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/connectivity.dart';
import '../theme/theme.dart';
import '../ui/ui.dart';

enum _Phase { loading, data, empty, error }

/// Shared body for a screen driven by one [AsyncValue]: header, offline
/// banner and a loading / data / empty / error switcher in a pull-to-refresh
/// list. Copy always comes from the caller.
class AsyncContentScaffold<T> extends ConsumerWidget {
  const AsyncContentScaffold({
    super.key,
    required this.value,
    required this.header,
    required this.loading,
    required this.data,
    this.isEmpty,
    this.empty,
    required this.errorTitle,
    required this.errorBody,
    required this.onRetry,
    this.errorLayout,
    required this.offlineMessage,
    required this.backOnlineMessage,
    this.onRefresh,
    this.refreshFailedMessage,
    this.padding = EdgeInsets.zero,
  }) : assert((isEmpty == null) == (empty == null)),
       assert((onRefresh == null) == (refreshFailedMessage == null));

  final AsyncValue<T> value;
  final Widget Function(BuildContext context, T? data, bool offline) header;
  final WidgetBuilder loading;
  final Widget Function(BuildContext context, T data) data;
  final bool Function(T data)? isEmpty;
  final WidgetBuilder? empty;
  final String errorTitle;
  final String errorBody;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, Widget errorState)? errorLayout;
  final String offlineMessage;
  final String backOnlineMessage;

  /// Resolves to true when the refresh succeeded.
  final Future<bool> Function()? onRefresh;
  final String? refreshFailedMessage;
  final EdgeInsetsGeometry padding;

  _Phase get _phase => switch (value) {
    AsyncError() => _Phase.error,
    AsyncData(:final value) =>
      isEmpty?.call(value) == true ? _Phase.empty : _Phase.data,
    _ => _Phase.loading,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offline = ref.watch(connectivityProvider).value == false;
    final reduced = ppReducedMotion(context);
    final duration = reduced ? Duration.zero : PPMotion.base;
    final phase = _phase;

    ref.listen(connectivityProvider, (previous, next) {
      if (previous?.value == false && next.value == true) {
        showPPToast(context, message: backOnlineMessage);
      }
    });

    final banner = offline
        ? Padding(
            padding: const EdgeInsets.only(top: PPSpacing.s4),
            child: PPOfflineBanner(message: offlineMessage),
          )
        : const SizedBox(width: double.infinity);

    final body = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: padding,
      children: [
        header(context, value.value, offline),
        // A zero-duration AnimatedSize asserts when its size changes, so
        // reduced motion drops the animation instead of zeroing it.
        if (reduced)
          banner
        else
          AnimatedSize(
            duration: PPMotion.base,
            curve: PPMotion.decelerate,
            alignment: Alignment.topCenter,
            child: banner,
          ),
        const SizedBox(height: PPSpacing.gapSection),
        AnimatedSwitcher(
          duration: duration,
          layoutBuilder: ppSwitcherLayout(alignment: Alignment.topCenter),
          // The switcher's Stack loosens width; this keeps every phase full
          // width even when a builder shrink-wraps.
          child: KeyedSubtree(
            key: ValueKey(phase),
            child: SizedBox(
              width: double.infinity,
              child: _buildPhase(context, phase),
            ),
          ),
        ),
      ],
    );

    final refresh = onRefresh;
    if (refresh == null) return body;
    return RefreshIndicator(
      // A refresh racing an in-flight build would be overwritten by it.
      notificationPredicate: (n) =>
          !value.isLoading && defaultScrollNotificationPredicate(n),
      onRefresh: () async {
        // RefreshIndicatorState.show() bypasses the predicate.
        if (value.isLoading) return;
        final hadContent = phase == _Phase.data || phase == _Phase.empty;
        final refreshed = await refresh();
        if (!refreshed && hadContent && context.mounted) {
          showPPToast(
            context,
            message: refreshFailedMessage!,
            kind: PPToastKind.error,
          );
        }
      },
      child: body,
    );
  }

  Widget _buildPhase(BuildContext context, _Phase phase) => switch (phase) {
    _Phase.error => _error(context),
    _Phase.data => data(context, value.requireValue),
    _Phase.empty => empty!(context),
    _Phase.loading => loading(context),
  };

  Widget _error(BuildContext context) {
    final errorState = Padding(
      padding: const EdgeInsets.symmetric(horizontal: PPSpacing.padScreen),
      child: PPErrorState(
        title: errorTitle,
        body: errorBody,
        onRetry: onRetry,
        retrying: value.isLoading,
      ),
    );
    return errorLayout?.call(context, errorState) ?? errorState;
  }
}
