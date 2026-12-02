import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../ui/ui.dart';

Future<void> copyWithToast(
  BuildContext context,
  String text,
  String message,
) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  showPPToast(context, message: message);
}
