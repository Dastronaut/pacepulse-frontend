import 'package:flutter_riverpod/misc.dart' show Override;

import '../core/platform/share_gateway.dart';
import '../features/home/data/home_repository_provider.dart';
import '../features/paywall/data/entitlement_notifier.dart';
import 'platform/mock_share_gateway.dart';
import 'repositories/mock_entitlement_notifier.dart';
import 'repositories/mock_home_repository.dart';
import 'world/mock_world.dart';

final List<Override> mockOverrides = [
  homeRepositoryProvider.overrideWith(
    (ref) => MockHomeRepository(ref.watch(mockWorldProvider)),
  ),
  shareGatewayProvider.overrideWithValue(const MockShareGateway()),
  entitlementProvider.overrideWith(MockEntitlementNotifier.new),
];
