import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/common_copy.dart';
import '../../../core/theme/theme.dart';
import '../../../core/ui/ui.dart';
import '../data/entitlement_notifier.dart';
import '../domain/entitlement.dart';
import '../domain/paywall_copy.dart';
import '../domain/paywall_source.dart';

class PaywallPlaceholderScreen extends ConsumerStatefulWidget {
  const PaywallPlaceholderScreen({super.key, required this.source});

  final PaywallSource source;

  @override
  ConsumerState<PaywallPlaceholderScreen> createState() =>
      _PaywallPlaceholderScreenState();
}

class _PaywallPlaceholderScreenState
    extends ConsumerState<PaywallPlaceholderScreen> {
  var _buying = false;

  Future<void> _buy() async {
    setState(() => _buying = true);
    await ref.read(entitlementProvider.notifier).purchase();
    // Closed mid-purchase: the route stays mounted through its exit
    // transition, and context.pop would close whatever is on top instead.
    if (!mounted || !(ModalRoute.isCurrentOf(context) ?? false)) return;
    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final premium = ref.watch(entitlementProvider) == Entitlement.premium;
    return Scaffold(
      appBar: PPAppBar.standard(
        title: PaywallCopy.title,
        trailing: PPIconButton(
          icon: PPIcons.x,
          semanticLabel: CommonCopy.close,
          onPressed: () =>
              context.pop(ref.read(entitlementProvider) == Entitlement.premium),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(PPSpacing.padScreen),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                premium ? PaywallCopy.statusPremium : PaywallCopy.statusFree,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: PPSpacing.gapStack),
              Text(
                widget.source.name,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: PPSpacing.gapSection),
              PPButton(
                label: PaywallCopy.buy,
                onPressed: _buy,
                loading: _buying,
                fullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
