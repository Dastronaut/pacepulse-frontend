import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/features/paywall/data/entitlement_notifier.dart';
import 'package:pacepulse/features/paywall/domain/entitlement.dart';
import 'package:pacepulse/mock/repositories/mock_entitlement_notifier.dart';
import 'package:pacepulse/mock/world/mock_world.dart';

void main() {
  late MockWorld world;
  late ProviderContainer container;

  setUp(() {
    world = MockWorld.seed(
      anchor: MockWorld.galleryAnchor,
      latency: Duration.zero,
    );
    container = ProviderContainer.test(
      overrides: [
        mockWorldProvider.overrideWithValue(world),
        entitlementProvider.overrideWith(MockEntitlementNotifier.new),
      ],
    );
  });

  test('starts free', () {
    expect(container.read(entitlementProvider), Entitlement.free);
  });

  test('purchase flips the world and the state to premium', () async {
    await container.read(entitlementProvider.notifier).purchase();
    expect(world.entitlement, Entitlement.premium);
    expect(container.read(entitlementProvider), Entitlement.premium);
  });
}
