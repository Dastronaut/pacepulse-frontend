import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';
import 'package:pacepulse/core/platform/share_gateway.dart';
import 'package:pacepulse/features/home/data/home_repository_provider.dart';
import 'package:pacepulse/features/paywall/data/entitlement_notifier.dart';
import 'package:pacepulse/mock/mock_overrides.dart';
import 'package:pacepulse/mock/platform/mock_share_gateway.dart';
import 'package:pacepulse/mock/repositories/mock_entitlement_notifier.dart';
import 'package:pacepulse/mock/repositories/mock_home_repository.dart';
import 'package:pacepulse/mock/world/mock_world.dart';

void main() {
  test('without mockOverrides each seam has no implementation', () {
    final c = ProviderContainer.test(retry: (_, _) => null);
    final noImplementation = throwsA(
      isA<ProviderException>().having(
        (e) => e.exception,
        'exception',
        isA<UnimplementedError>(),
      ),
    );
    expect(() => c.read(homeRepositoryProvider), noImplementation);
    expect(() => c.read(shareGatewayProvider), noImplementation);
    expect(() => c.read(entitlementProvider), noImplementation);
  });

  test('mockOverrides resolve every seam', () {
    final c = ProviderContainer.test(
      overrides: [
        ...mockOverrides,
        mockWorldProvider.overrideWithValue(
          MockWorld.seed(
            anchor: MockWorld.galleryAnchor,
            latency: Duration.zero,
          ),
        ),
      ],
    );
    expect(c.read(homeRepositoryProvider), isA<MockHomeRepository>());
    expect(c.read(shareGatewayProvider), isA<MockShareGateway>());
    expect(
      c.read(entitlementProvider.notifier),
      isA<MockEntitlementNotifier>(),
    );
  });
}
