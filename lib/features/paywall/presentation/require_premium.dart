import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../data/entitlement_notifier.dart';
import '../domain/entitlement.dart';
import '../domain/paywall_source.dart';

Future<bool> requirePremium(
  BuildContext context,
  WidgetRef ref, {
  required PaywallSource source,
}) async {
  if (ref.read(entitlementProvider) == Entitlement.premium) return true;
  // A system back pops with null. Nothing may touch ref or context after the
  // await: the opener can be gone by the time the paywall closes.
  return await context.push<bool>(Routes.paywall(source)) ?? false;
}
