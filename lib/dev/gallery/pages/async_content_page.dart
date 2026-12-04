import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/connectivity.dart';
import '../../../core/presentation/async_content_scaffold.dart';
import '../../../core/theme/theme.dart';
import '../../../core/ui/ui.dart';
import '../gallery.dart';

class AsyncContentGalleryPage extends StatelessWidget {
  const AsyncContentGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const Key('async_content_list'),
      children: [
        _specimen('Loading', const AsyncLoading<List<String>>()),
        _specimen(
          'Data',
          const AsyncData<List<String>>(['Morning run', 'Evening ride']),
        ),
        _specimen('Empty', const AsyncData<List<String>>([])),
        _specimen(
          'Error',
          AsyncError<List<String>>(Exception('x'), StackTrace.empty),
        ),
        // The scaffold's error phase while a Retry reload is in flight.
        GallerySection(
          title: 'Error, retrying',
          child: PPErrorState(
            title: 'Could not load',
            body: 'Placeholder error copy.',
            onRetry: () {},
            retrying: true,
          ),
        ),
        _specimen(
          'Offline',
          const AsyncData<List<String>>(['Morning run']),
          online: false,
        ),
      ],
    );
  }

  Widget _specimen(
    String title,
    AsyncValue<List<String>> value, {
    bool online = true,
  }) {
    return GallerySection(
      title: title,
      child: SizedBox(
        height: 260,
        child: ProviderScope(
          overrides: [
            connectivityProvider.overrideWith((ref) => Stream.value(online)),
          ],
          child: AsyncContentScaffold<List<String>>(
            value: value,
            header: (context, data, offline) => Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: PPSpacing.padScreen,
              ),
              child: Text(
                'Header',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            loading: (_) => const Padding(
              padding: EdgeInsets.symmetric(horizontal: PPSpacing.padScreen),
              child: PPSkeleton(height: 64),
            ),
            data: (_, items) => Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: PPSpacing.padScreen,
              ),
              child: Column(
                spacing: PPSpacing.s2,
                children: [
                  for (final item in items)
                    PPListCard(
                      tone: PPListCardTone.placeholder,
                      title: item,
                      subtitle: 'Placeholder',
                    ),
                ],
              ),
            ),
            isEmpty: (items) => items.isEmpty,
            empty: (_) => const PPEmptyState(
              title: 'Nothing yet',
              body: 'Placeholder empty copy.',
            ),
            errorTitle: 'Could not load',
            errorBody: 'Placeholder error copy.',
            onRetry: () {},
            offlineMessage: "You're offline",
            backOnlineMessage: 'Back online',
          ),
        ),
      ),
    );
  }
}
