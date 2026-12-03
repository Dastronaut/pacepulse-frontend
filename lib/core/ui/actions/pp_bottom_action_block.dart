import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import 'pp_button.dart';

class PPBottomActionBlock extends StatelessWidget {
  const PPBottomActionBlock({
    super.key,
    required this.primaryLabel,
    this.onPrimary,
    this.primaryLoading = false,
    this.primarySize = PPButtonSize.lg,
    this.caption,
    this.secondary,
  });

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final bool primaryLoading;
  final PPButtonSize primarySize;
  final String? caption;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PPButton(
          label: primaryLabel,
          onPressed: onPrimary,
          loading: primaryLoading,
          size: primarySize,
          fullWidth: true,
        ),
        if (caption != null) ...[
          const SizedBox(height: PPSpacing.s2),
          Text(
            caption!,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium!.copyWith(
              color: theme.extension<PPColors>()!.onSurfaceFaint,
            ),
          ),
        ],
        if (secondary != null) ...[
          const SizedBox(height: PPSpacing.s2),
          secondary!,
        ],
      ],
    );
  }
}
