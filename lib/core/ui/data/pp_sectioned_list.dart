import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import 'pp_section_header.dart';

class PPSection {
  const PPSection({
    required this.title,
    this.trailing,
    this.busy = false,
    required this.children,
  });

  final String title;
  final String? trailing;
  final bool busy;
  final List<Widget> children;
}

/// Scrolling list of [PPSection]s: header, then children separated by
/// [itemGap]. With [stickyHeaders] each header pins until the next one
/// pushes it out.
///
/// Horizontal [padding] is applied per sliver, not around the scroll view,
/// so a pinned header's opaque surface spans the full width.
class PPSectionedList extends StatelessWidget {
  const PPSectionedList({
    super.key,
    required this.sections,
    this.stickyHeaders = false,
    this.padding = const EdgeInsets.symmetric(horizontal: PPSpacing.padScreen),
    this.headerGap = PPSpacing.s3,
    this.itemGap = PPSpacing.s3,
    this.sectionGap = PPSpacing.s4,
    this.controller,
    this.physics,
  });

  final List<PPSection> sections;
  final bool stickyHeaders;
  final EdgeInsetsGeometry padding;
  final double headerGap;
  final double itemGap;
  final double sectionGap;
  final ScrollController? controller;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    final pad = padding.resolve(Directionality.of(context));
    final surface = Theme.of(context).colorScheme.surface;
    final side = EdgeInsets.only(left: pad.left, right: pad.right);

    Widget header(PPSection s) => Padding(
      padding: side.copyWith(bottom: headerGap),
      child: PPSectionHeader(
        title: s.title,
        trailing: s.trailing,
        busy: s.busy,
      ),
    );

    return CustomScrollView(
      controller: controller,
      physics: physics,
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: pad.top)),
        for (var i = 0; i < sections.length; i++)
          SliverMainAxisGroup(
            slivers: [
              // Only a pinned header needs the opaque canvas under it.
              if (stickyHeaders)
                PinnedHeaderSliver(
                  child: ColoredBox(color: surface, child: header(sections[i])),
                )
              else
                SliverToBoxAdapter(child: header(sections[i])),
              SliverPadding(
                padding: side.copyWith(
                  bottom: i == sections.length - 1 ? 0 : sectionGap,
                ),
                sliver: SliverList.separated(
                  itemCount: sections[i].children.length,
                  itemBuilder: (_, j) => sections[i].children[j],
                  separatorBuilder: (_, _) => SizedBox(height: itemGap),
                ),
              ),
            ],
          ),
        SliverToBoxAdapter(child: SizedBox(height: pad.bottom)),
      ],
    );
  }
}
