import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/ui/ui.dart';
import '../gallery.dart';

class CompositesGalleryPage extends StatelessWidget {
  const CompositesGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const Key('composites_list'),
      children: [
        const GallerySection(
          title: 'PPSectionHeader',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: PPSpacing.s4,
            children: [
              PPSectionHeader(
                title: 'June 2026',
                trailing: '9 workouts · 64.2 km',
              ),
              PPSectionHeader(title: 'Found nearby', busy: true),
              PPSectionHeader(title: 'Requests · 1'),
            ],
          ),
        ),
        GallerySection(
          title: 'PPSectionedList (sticky)',
          child: SizedBox(
            height: 320,
            child: PPSectionedList(
              stickyHeaders: true,
              padding: EdgeInsets.zero,
              sections: [
                for (final month in ['June 2026', 'May 2026', 'April 2026'])
                  PPSection(
                    title: month,
                    trailing: '6 workouts',
                    children: [
                      for (var i = 1; i <= 6; i++)
                        _PlaceholderRow(label: 'Workout $i'),
                    ],
                  ),
              ],
            ),
          ),
        ),
        GallerySection(
          title: 'PPFieldLabel',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: PPSpacing.s2,
            children: [
              const PPFieldLabel(text: 'Type'),
              PPChoicePills(
                options: const ['Run', 'Ride', 'Walk'],
                selectedIndex: 0,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'PPBottomActionBlock',
          child: Column(
            spacing: PPSpacing.s6,
            children: [
              PPBottomActionBlock(
                primaryLabel: 'Start run',
                onPrimary: () {},
                caption: 'Starts with a 3-2-1 countdown',
              ),
              PPBottomActionBlock(
                primaryLabel: 'Apply filters',
                primarySize: PPButtonSize.md,
                onPrimary: () {},
                secondary: PPButton(
                  label: 'Reset',
                  variant: PPButtonVariant.ghost,
                  onPressed: () {},
                  fullWidth: true,
                ),
              ),
              PPBottomActionBlock(
                primaryLabel: 'Share result',
                onPrimary: () {},
                secondary: Row(
                  spacing: PPSpacing.s2,
                  children: [
                    Expanded(
                      child: PPButton(
                        label: 'Rematch',
                        variant: PPButtonVariant.secondary,
                        onPressed: () {},
                        fullWidth: true,
                      ),
                    ),
                    Expanded(
                      child: PPButton(
                        label: 'Done',
                        variant: PPButtonVariant.ghost,
                        onPressed: () {},
                        fullWidth: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'PPPinnedFooterLayout',
          child: SizedBox(
            height: 360,
            child: PPPinnedFooterLayout(
              body: Text(
                List.filled(
                  12,
                  'Body content scrolls above the footer.',
                ).join(' '),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              footer: PPBottomActionBlock(
                primaryLabel: 'Start run',
                onPrimary: () {},
              ),
            ),
          ),
        ),
        GallerySection(
          title: 'PPListCard',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: PPSpacing.s3,
            children: [
              PPListCard(
                icon: PPIcons.crown,
                tone: PPListCardTone.accent,
                title: '5K',
                titleTag: const PPChip(
                  label: 'NEW',
                  variant: PPChipVariant.newItem,
                ),
                subtitle: 'Today · Morning run',
                value: '28:41',
                accentValue: true,
              ),
              PPListCard(
                icon: PPIcons.crown,
                tone: PPListCardTone.accent,
                title: '1K',
                subtitle: '12 Mar 2026',
                value: '4:52',
              ),
              PPListCard(
                icon: PPIcons.crown,
                title: 'Tuesday tempo',
                subtitle: 'You placed 2nd of 5 · 9 Jun',
                showChevron: true,
                onTap: () {},
              ),
              const PPListCard(
                icon: PPIcons.crown,
                title: 'Apple Health',
                subtitle: 'Last sync today 7:32',
                monoSubtitle: true,
                trailing: PPChip(label: 'On', variant: PPChipVariant.success),
              ),
              PPListCard(
                tone: PPListCardTone.placeholder,
                title: 'Health Connect',
                subtitle: 'Android only',
                trailing: PPButton(
                  label: 'Connect',
                  size: PPButtonSize.sm,
                  variant: PPButtonVariant.secondary,
                  onPressed: () {},
                ),
              ),
              const PPListCard(
                icon: PPIcons.crown,
                dense: true,
                title: 'Jon cheered your morning run',
                subtitle: '1 h ago',
              ),
              const PPListCard.skeleton(),
              const PPListCard.skeleton(hasDetail: true),
            ],
          ),
        ),
        GallerySection(
          title: 'PPPersonRow',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: PPSpacing.s3,
            children: [
              PPPersonRow(
                name: 'Marta K.',
                initials: 'MK',
                subtitle: '21-day streak',
                subtitleIcon: PPIcons.flame,
                carded: true,
                trailing: PPIconButton(
                  icon: PPIcons.zap,
                  style: PPIconButtonStyle.tonalAccent,
                  semanticLabel: 'Nudge Marta',
                  onPressed: () {},
                ),
              ),
              PPPersonRow(
                name: 'Jon T.',
                initials: 'JT',
                subtitle: 'last run yesterday',
                carded: true,
                trailing: PPIconButton(
                  icon: PPIcons.zap,
                  style: PPIconButtonStyle.tonalAccent,
                  semanticLabel: 'Nudge Jon',
                  onPressed: () {},
                ),
              ),
              PPPersonRow(
                name: 'Sam P.',
                initials: 'SP',
                subtitle: '@sam-runs',
                carded: true,
                trailing: PPButton(
                  label: 'Add',
                  size: PPButtonSize.sm,
                  variant: PPButtonVariant.secondary,
                  onPressed: () {},
                ),
              ),
              const PPSettingsGroup(
                dividerInset: 0,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: PPSpacing.s4),
                    child: PPPersonRow(
                      name: 'You',
                      initials: 'YO',
                      avatarSize: PPAvatarSize.s36,
                      avatarTone: PPAvatarTone.self,
                      nameTag: PPIcon(PPIcons.crown, size: PPIconSize.s20),
                      trailing: PPChip(
                        label: 'Ready',
                        variant: PPChipVariant.success,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: PPSpacing.s4),
                    child: PPPersonRow(
                      name: 'Alex L.',
                      initials: 'AL',
                      avatarSize: PPAvatarSize.s36,
                      strongName: false,
                      trailing: PPChip(
                        label: 'Invited',
                        variant: PPChipVariant.neutral,
                      ),
                    ),
                  ),
                ],
              ),
              const PPPersonRow.skeleton(carded: true),
            ],
          ),
        ),
        GallerySection(
          title: 'PPStatStrip',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: PPSpacing.s4,
            children: [
              const PPStatStrip(
                items: [
                  PPStatStripItem(label: 'Distance', value: '5.21'),
                  PPStatStripItem(label: 'Time', value: '28:41'),
                  PPStatStripItem(label: 'Pace', value: '5:31', accent: true),
                  PPStatStripItem(label: 'Calories', value: '486'),
                ],
              ),
              PPStatStrip(
                style: PPStatStripStyle.docked,
                items: const [
                  PPStatStripItem(label: 'Time', value: '12:24'),
                  PPStatStripItem(label: 'Dist', value: '2.31'),
                  PPStatStripItem(label: 'Pace', value: '5:08'),
                  PPStatStripItem(
                    label: 'Leader',
                    value: '+0:04',
                    accent: true,
                  ),
                ],
                trailing: PPIconButton(
                  icon: PPIcons.pause,
                  style: PPIconButtonStyle.filled,
                  semanticLabel: 'Pause',
                  onPressed: () {},
                ),
              ),
              const PPStatStrip(
                style: PPStatStripStyle.profile,
                items: [
                  PPStatStripItem(label: 'workouts', value: '86'),
                  PPStatStripItem(label: 'records', value: '6'),
                  PPStatStripItem(label: 'friends', value: '12'),
                ],
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'PPInviteCodeCard',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: PPSpacing.s4,
            children: [
              PPInviteCodeCard(
                code: 'PACE-4821',
                title: 'Invite code',
                onCopy: () {},
                shareLabel: 'Share invite link',
                onShare: () {},
              ),
              PPInviteCodeCard(
                code: 'PACE-DN42',
                shareLabel: 'Share invite link',
                onShare: () {},
              ),
            ],
          ),
        ),
        const GallerySection(
          title: 'PPDecisionActions',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: PPSpacing.s3,
            children: [
              _DecisionSpecimen(trailing: false),
              _DecisionSpecimen(trailing: true),
              Text('Placeholder captions — ⚠ awaiting design sign-off'),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlaceholderRow extends StatelessWidget {
  const _PlaceholderRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 56,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: PPSpacing.s4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(PPRadius.md),
      ),
      child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}

/// The drawn placements: a label decline under the text of a start-aligned
/// card (Challenges upcoming, inbox), or an icon decline trailing a person
/// row (Add friend requests).
class _DecisionSpecimen extends StatefulWidget {
  const _DecisionSpecimen({required this.trailing});

  final bool trailing;

  @override
  State<_DecisionSpecimen> createState() => _DecisionSpecimenState();
}

class _DecisionSpecimenState extends State<_DecisionSpecimen> {
  PPDecisionState _state = PPDecisionState.pending;

  void _go(PPDecisionState state) => setState(() => _state = state);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final actions = PPDecisionActions(
      state: _state,
      acceptLabel: 'Accept',
      declineLabel: widget.trailing ? null : 'Decline',
      acceptedCaption: "You're in",
      declinedCaption: 'Declined',
      alignment: widget.trailing
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.topStart,
      onAccept: () => _go(PPDecisionState.accepted),
      onDecline: () => _go(PPDecisionState.declined),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: PPSpacing.s2,
      children: [
        if (widget.trailing)
          PPPersonRow(
            name: 'Sam P.',
            initials: 'SP',
            subtitle: '@sam-runs',
            carded: true,
            trailing: actions,
          )
        else
          Container(
            padding: const EdgeInsets.all(PPSpacing.s4),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(PPRadius.lg),
              boxShadow: dark ? null : theme.extension<PPColors>()!.shadow1,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: PPSpacing.s3,
              children: [
                Text(
                  'Tuesday tempo · Thu 18:00',
                  style: theme.textTheme.bodyMedium,
                ),
                actions,
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: PPButton(
            label: 'Reset',
            variant: PPButtonVariant.ghost,
            size: PPButtonSize.sm,
            onPressed: () => _go(PPDecisionState.pending),
          ),
        ),
      ],
    );
  }
}
