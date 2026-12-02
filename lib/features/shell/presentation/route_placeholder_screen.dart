import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/common_copy.dart';
import '../../../core/theme/theme.dart';
import '../../../core/ui/ui.dart';

abstract final class RoutePlaceholderCopy {
  // placeholder — replaced by Flows 2–7
  static String coming(String title) => '$title — coming';
}

class RoutePlaceholderScreen extends StatelessWidget {
  const RoutePlaceholderScreen({
    super.key,
    required this.title,
    required this.flow,
    required this.location,
    this.modal = false,
  });

  final String title;
  final String flow;
  final String location;
  final bool modal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: PPAppBar.standard(
        title: title,
        onBack: modal ? null : () => context.pop(),
        trailing: modal
            ? PPIconButton(
                icon: PPIcons.x,
                semanticLabel: CommonCopy.close,
                onPressed: () => context.pop(),
              )
            : null,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(PPSpacing.padScreen),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                RoutePlaceholderCopy.coming(title),
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: PPSpacing.gapStack),
              Text(
                flow,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
              const SizedBox(height: PPSpacing.gapInline),
              Text(
                location,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
