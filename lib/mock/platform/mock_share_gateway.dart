import 'package:flutter/widgets.dart';

import '../../core/platform/share_gateway.dart';
import '../../core/ui/ui.dart';

abstract final class MockCopy {
  // placeholder — replaced by Flow 3
  static const shareSheet = 'Share sheet (mock)';
}

class MockShareGateway implements ShareGateway {
  const MockShareGateway();

  @override
  Future<void> shareText(BuildContext context, String text) async =>
      showPPToast(context, message: MockCopy.shareSheet);

  @override
  Future<void> shareLink(
    BuildContext context,
    Uri link, {
    String? text,
  }) async => showPPToast(context, message: MockCopy.shareSheet);
}
