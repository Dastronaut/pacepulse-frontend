import '../../features/paywall/data/entitlement_notifier.dart';
import '../../features/paywall/domain/entitlement.dart';
import '../world/mock_world.dart';

class MockEntitlementNotifier extends EntitlementNotifier {
  @override
  Entitlement build() => ref.watch(mockWorldProvider).entitlement;

  @override
  Future<void> purchase() async {
    final world = ref.read(mockWorldProvider);
    await Future<void>.delayed(world.latency);
    world.entitlement = Entitlement.premium;
    state = Entitlement.premium;
  }
}
