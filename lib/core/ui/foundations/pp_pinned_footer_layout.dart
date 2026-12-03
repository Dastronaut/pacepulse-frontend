import 'package:flutter/material.dart';

import '../../theme/theme.dart';

// 28 px screen-bottom footer pad (foundation spec, Constraints; was
// `_screenBottomPad` in the wizard).
const double _screenBottomPad = 28;

class PPPinnedFooterLayout extends StatelessWidget {
  const PPPinnedFooterLayout({
    super.key,
    required this.body,
    required this.footer,
    this.bodyPadding = const EdgeInsets.only(
      top: PPSpacing.s3,
      left: PPSpacing.s5,
      right: PPSpacing.s5,
    ),
  });

  final Widget body;
  final Widget footer;
  final EdgeInsetsGeometry bodyPadding;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(padding: bodyPadding, child: body),
        ),
        Padding(
          padding: const EdgeInsets.only(
            top: PPSpacing.s4,
            left: PPSpacing.s5,
            right: PPSpacing.s5,
            bottom: _screenBottomPad,
          ),
          child: footer,
        ),
      ],
    );
  }
}
