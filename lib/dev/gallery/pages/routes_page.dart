import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/designed_routes.dart';
import '../../../core/ui/ui.dart';
import '../gallery.dart';

class RoutesGalleryPage extends StatelessWidget {
  const RoutesGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final byFlow = <String, List<DesignedRoute>>{};
    for (final route in designedRoutes) {
      byFlow.putIfAbsent(route.flow, () => []).add(route);
    }

    // GalleryFrame's ColoredBox would hide the tiles' ink; a transparent
    // Material gives them a surface above it.
    return Material(
      type: MaterialType.transparency,
      child: ListView(
        children: [
          for (final MapEntry(key: flow, value: routes) in byFlow.entries)
            GallerySection(
              title: flow,
              child: Column(
                children: [
                  for (final route in routes)
                    ListTile(
                      key: ValueKey(route.sample),
                      contentPadding: EdgeInsets.zero,
                      title: Text(route.title),
                      subtitle: Text(route.sample),
                      trailing: const PPIcon(PPIcons.chevronRight),
                      // A push lands above /gallery on the root navigator,
                      // so popping returns here.
                      onTap: () => context.push(route.sample),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
