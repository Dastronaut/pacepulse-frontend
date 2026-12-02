import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/home_screen.dart';
import '../../features/paywall/domain/paywall_source.dart';
import '../../features/paywall/presentation/paywall_placeholder_screen.dart';
import '../domain/activity.dart';
import 'routes.dart';

enum RoutePresentation { push, modal }

class DesignedRoute {
  const DesignedRoute({
    required this.title,
    required this.flow,
    required this.path,
    required this.sample,
    this.presentation = RoutePresentation.push,
    this.builder,
    this.redirect,
  });

  final String title;
  final String flow;
  final String path;
  final String sample;
  final RoutePresentation presentation;
  // Null shows the RoutePlaceholderScreen.
  final GoRouterWidgetBuilder? builder;
  final GoRouterRedirect? redirect;
}

final List<DesignedRoute> designedRoutes = [
  // placeholder — replaced by Flow 2
  DesignedRoute(
    title: 'Workout — pre-start',
    flow: 'Flow 2',
    path: Routes.workoutStartPath,
    sample: Routes.workoutStart(ActivityType.run),
    presentation: RoutePresentation.modal,
    redirect: _knownActivityType,
  ),
  DesignedRoute(
    title: 'Workout — live run',
    flow: 'Flow 2',
    path: Routes.workoutLivePath,
    sample: Routes.workoutLive(ActivityType.run),
    redirect: _knownActivityType,
  ),
  DesignedRoute(
    title: 'Workout — summary',
    flow: 'Flow 2',
    path: Routes.workoutSummaryPath,
    sample: Routes.workoutSummary('a1'),
    presentation: RoutePresentation.modal,
  ),
  // placeholder — replaced by Flow 3
  DesignedRoute(
    title: 'History — workout detail',
    flow: 'Flow 3',
    path: Routes.activityDetailPath,
    sample: Routes.activityDetail('a1'),
  ),
  const DesignedRoute(
    title: 'History — stats overview',
    flow: 'Flow 3',
    path: Routes.stats,
    sample: Routes.stats,
  ),
  const DesignedRoute(
    title: 'History — personal records',
    flow: 'Flow 3',
    path: Routes.records,
    sample: Routes.records,
  ),
  // placeholder — replaced by Flow 4
  DesignedRoute(
    title: 'Challenges — create',
    flow: 'Flow 4',
    path: Routes.challengeCreatePath,
    sample: Routes.challengeCreate(),
  ),
  DesignedRoute(
    title: 'Challenges — lobby',
    flow: 'Flow 4',
    path: Routes.challengeLobbyPath,
    sample: Routes.challengeLobby('c1'),
    presentation: RoutePresentation.modal,
  ),
  DesignedRoute(
    title: 'Challenges — live race',
    flow: 'Flow 4',
    path: Routes.challengeLivePath,
    sample: Routes.challengeLive('c1'),
  ),
  DesignedRoute(
    title: 'Challenges — results',
    flow: 'Flow 4',
    path: Routes.challengeResultsPath,
    sample: Routes.challengeResults('c1'),
  ),
  // placeholder — replaced by Flow 6
  DesignedRoute(
    title: 'Paywall variant A',
    flow: 'Flow 6',
    path: Routes.paywallPath,
    sample: Routes.paywall(PaywallSource.stats),
    presentation: RoutePresentation.modal,
    redirect: _knownPaywallSource,
    builder: (context, state) => PaywallPlaceholderScreen(
      source: PaywallSource.values.byName(state.uri.queryParameters['source']!),
    ),
  ),
  const DesignedRoute(
    title: 'Subscription',
    flow: 'Flow 6',
    path: Routes.subscription,
    sample: Routes.subscription,
  ),
  const DesignedRoute(
    title: 'Settings root',
    flow: 'Flow 6',
    path: Routes.settings,
    sample: Routes.settings,
  ),
  const DesignedRoute(
    title: 'Notification prefs',
    flow: 'Flow 6',
    path: Routes.settingsNotifications,
    sample: Routes.settingsNotifications,
  ),
  const DesignedRoute(
    title: 'Units & preferences',
    flow: 'Flow 6',
    path: Routes.settingsUnits,
    sample: Routes.settingsUnits,
  ),
  const DesignedRoute(
    title: 'Health integrations',
    flow: 'Flow 6',
    path: Routes.settingsHealth,
    sample: Routes.settingsHealth,
  ),
  const DesignedRoute(
    title: 'Connected devices',
    flow: 'Flow 6',
    path: Routes.settingsDevices,
    sample: Routes.settingsDevices,
  ),
  DesignedRoute(
    title: 'Device detail',
    flow: 'Flow 6',
    path: Routes.deviceDetailPath,
    sample: Routes.deviceDetail('d1'),
  ),
  const DesignedRoute(
    title: 'About & legal',
    flow: 'Flow 6',
    path: Routes.settingsAbout,
    sample: Routes.settingsAbout,
  ),
  // placeholder — replaced by Flow 7
  const DesignedRoute(
    title: 'Friends',
    flow: 'Flow 7',
    path: Routes.friends,
    sample: Routes.friends,
  ),
  const DesignedRoute(
    title: 'Add friend',
    flow: 'Flow 7',
    path: Routes.addFriend,
    sample: Routes.addFriend,
  ),
  const DesignedRoute(
    title: 'Activity feed',
    flow: 'Flow 7',
    path: Routes.feed,
    sample: Routes.feed,
  ),
  const DesignedRoute(
    title: 'Notifications inbox',
    flow: 'Flow 7',
    path: Routes.inbox,
    sample: Routes.inbox,
  ),
];

// Route parameters are untrusted input: an unknown value sends the user Home
// rather than throwing on a stale deep link.
String? _knownActivityType(BuildContext context, GoRouterState state) =>
    ActivityType.values.asNameMap().containsKey(state.pathParameters['type'])
    ? null
    : HomeScreen.path;

String? _knownPaywallSource(BuildContext context, GoRouterState state) =>
    PaywallSource.values.asNameMap().containsKey(
      state.uri.queryParameters['source'],
    )
    ? null
    : HomeScreen.path;
