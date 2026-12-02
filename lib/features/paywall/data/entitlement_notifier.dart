import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/entitlement.dart';

part 'entitlement_notifier.g.dart';

@Riverpod(keepAlive: true)
class EntitlementNotifier extends _$EntitlementNotifier {
  @override
  Entitlement build() =>
      throw UnimplementedError('Entitlement: no real implementation yet');

  Future<void> purchase() =>
      throw UnimplementedError('Entitlement: no real implementation yet');
}
