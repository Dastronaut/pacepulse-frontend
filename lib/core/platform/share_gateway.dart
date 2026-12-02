import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'share_gateway.g.dart';

abstract interface class ShareGateway {
  Future<void> shareText(BuildContext context, String text);
  Future<void> shareLink(BuildContext context, Uri link, {String? text});
}

@Riverpod(keepAlive: true)
ShareGateway shareGateway(Ref ref) =>
    throw UnimplementedError('ShareGateway: no real implementation yet');
