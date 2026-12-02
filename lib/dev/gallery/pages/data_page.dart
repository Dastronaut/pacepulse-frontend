import 'package:flutter/material.dart';

import '../../../core/ui/ui.dart';
import '../gallery.dart';

class DataGalleryPage extends StatelessWidget {
  const DataGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListView(
      children: [
        const GallerySection(
          title: 'PPActivityRings',
          child: PPActivityRings(
            move: 0.8,
            exercise: 0.5,
            steps: 0.3,
            child: Text('82%'),
          ),
        ),
        GallerySection(
          title: 'PPActivityRing (single)',
          child: PPActivityRing(
            value: 1,
            size: 170,
            thickness: 14,
            color: colorScheme.primary,
            child: const Text('2nd'),
          ),
        ),
        const GallerySection(
          title: 'PPMetricDisplay (display)',
          child: PPMetricDisplay(
            label: 'Distance',
            value: '4.62',
            unit: 'km',
          ),
        ),
        const GallerySection(
          title: 'PPMetricDisplay (mono)',
          child: PPMetricDisplay(
            label: 'Time',
            value: '28:41',
            face: PPMetricFace.mono,
          ),
        ),
        const GallerySection(
          title: 'PPMetricDisplay (live)',
          child: PPMetricDisplay(
            label: 'Heart rate',
            value: '152',
            unit: 'bpm',
            live: true,
          ),
        ),
        const GallerySection(
          title: 'PPMetricDisplay (accent)',
          child: PPMetricDisplay(
            label: 'Elevation',
            value: '1256',
            unit: 'm',
            accent: true,
          ),
        ),
        GallerySection(
          title: 'PPStatTile',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PPStatTile(
                icon: PPIcons.flame,
                label: 'Calories',
                value: '486',
              ),
              const SizedBox(width: 16),
              const PPStatTile(
                icon: PPIcons.route,
                label: 'Distance',
                value: '5.2',
                unit: 'km',
              ),
            ],
          ),
        ),
        const GallerySection(
          title: 'PPStatTile (standalone)',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StatGrid(
                tiles: [
                  PPStatTile(
                    label: 'Distance',
                    value: '5.21',
                    unit: 'km',
                    surface: PPStatTileSurface.standalone,
                  ),
                  PPStatTile(
                    label: 'Time',
                    value: '28:41',
                    surface: PPStatTileSurface.standalone,
                  ),
                  PPStatTile(
                    label: 'Avg pace',
                    value: '5:31',
                    unit: '/km',
                    surface: PPStatTileSurface.standalone,
                    accentValue: true,
                  ),
                  PPStatTile(
                    label: 'Calories',
                    value: '486',
                    surface: PPStatTileSurface.standalone,
                  ),
                ],
              ),
              SizedBox(height: 16),
              _StatGrid(
                tiles: [
                  PPStatTile(
                    label: 'Distance',
                    value: '142.6',
                    unit: 'km',
                    sub: '▲ 8% vs May',
                    subTone: PPStatTone.positive,
                    surface: PPStatTileSurface.standalone,
                  ),
                  PPStatTile(
                    label: 'Workouts',
                    value: '18',
                    sub: '– same as May',
                    surface: PPStatTileSurface.standalone,
                  ),
                  PPStatTile(
                    label: 'Avg pace',
                    value: '5:31',
                    unit: '/km',
                    sub: '▲ 0:12 faster',
                    subTone: PPStatTone.positive,
                    surface: PPStatTileSurface.standalone,
                  ),
                  PPStatTile(
                    label: 'Elevation',
                    value: '1,240',
                    unit: 'm',
                    sub: '▼ 6% vs May',
                    subTone: PPStatTone.loss,
                    surface: PPStatTileSurface.standalone,
                  ),
                ],
              ),
            ],
          ),
        ),
        const GallerySection(
          title: 'PPWorkoutCard',
          child: PPWorkoutCard(
            icon: PPIcons.footprints,
            title: 'Morning run',
            meta: 'Today · 06:24',
            stats: '5.21 km · 28:41 · 5:31 /km',
            showPr: false,
          ),
        ),
        const GallerySection(
          title: 'PPWorkoutCard (with PR)',
          child: PPWorkoutCard(
            icon: PPIcons.bike,
            title: 'Evening ride',
            meta: 'Yesterday · 19:10',
            stats: '18.4 km · 54:20 · 2:56 /km',
            showPr: true,
          ),
        ),
        const GallerySection(
          title: 'PPProgressBar (0.62)',
          child: SizedBox(
            width: 200,
            child: PPProgressBar(
              value: 0.62,
              label: 'Distance',
              valueLabel: '6.2 km',
            ),
          ),
        ),
        const GallerySection(
          title: 'PPProgressBar (goal hit 1.0)',
          child: SizedBox(
            width: 200,
            child: PPProgressBar(
              value: 1.0,
              label: 'Calories',
              valueLabel: '500 kcal',
              goalHit: true,
            ),
          ),
        ),
        const GallerySection(
          title: 'PPChartCard',
          child: PPChartCard(
            title: 'Distance',
            series: [
              [4.1, 5.3, 4.8, 6.2, 5.9, 7.0, 6.4],
              [3.0, 3.4, 3.9, 3.6, 4.2, 4.0, 4.6],
            ],
            periods: ['W', 'M', '6M', 'Y'],
          ),
        ),
        const GallerySection(
          title: 'PPElevationProfile',
          child: PPElevationProfile(
            elevations: [
              120,
              135,
              128,
              150,
              170,
              165,
              190,
              210,
              195,
              180,
              160,
            ],
          ),
        ),
        GallerySection(
          title: 'PPHRZoneBar',
          child: SizedBox(
            width: 200,
            child: PPHRZoneBar(
              fractions: [0.15, 0.20, 0.35, 0.25, 0.05],
            ),
          ),
        ),
        GallerySection(
          title: 'PPHRZoneBar (active zone 4 with legend)',
          child: SizedBox(
            width: 200,
            child: PPHRZoneBar(
              fractions: [0.1, 0.2, 0.3, 0.3, 0.1],
              activeZone: 4,
              legendTimes: ['0:45', '2:15', '5:30', '8:00', '2:30'],
            ),
          ),
        ),
        const GallerySection(
          title: 'Splits',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PPSplitsHeader(),
              PPSplitsRow(km: '1', pace: '5:42'),
              PPSplitsRow(km: '2', pace: '5:31', deltaSeconds: -11, fastest: true),
              PPSplitsRow(km: '3', pace: '5:50', deltaSeconds: 19),
            ],
          ),
        ),
        GallerySection(
          title: 'PPAvatar / stack',
          child: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PPAvatar(initials: 'TL', size: PPAvatarSize.s48),
                  const SizedBox(width: 16),
                  const PPAvatar(initials: 'MK', size: PPAvatarSize.s40),
                  const SizedBox(width: 16),
                  const PPAvatar(initials: 'JT', size: PPAvatarSize.s32),
                  const SizedBox(width: 16),
                  const PPAvatar(initials: 'AL', size: PPAvatarSize.s24),
                ],
              ),
              const SizedBox(height: 16),
              const PPAvatar(
                initials: 'PR',
                size: PPAvatarSize.s40,
                premium: true,
              ),
              const SizedBox(height: 16),
              const PPAvatarStack(
                initials: ['MK', 'JT', 'AL'],
                overflow: 3,
              ),
            ],
          ),
        ),
        const GallerySection(
          title: 'PPAvatar sizes + self',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PPAvatar(initials: 'DN', size: PPAvatarSize.s72),
              SizedBox(width: 16),
              PPAvatar(initials: 'MK', size: PPAvatarSize.s44),
              SizedBox(width: 16),
              PPAvatar(initials: 'AL', size: PPAvatarSize.s36),
              SizedBox(width: 16),
              PPAvatar(
                initials: 'DN',
                size: PPAvatarSize.s36,
                tone: PPAvatarTone.self,
              ),
              SizedBox(width: 16),
              PPAvatar(
                initials: 'DN',
                size: PPAvatarSize.s44,
                tone: PPAvatarTone.self,
                premium: true,
              ),
            ],
          ),
        ),
        const GallerySection(
          title: 'PPStepper (hold to repeat)',
          child: _HoldStepperDemo(),
        ),
        const GallerySection(
          title: 'PPLeaderboardRow',
          child: Column(
            children: [
              PPLeaderboardRow(
                rank: 1,
                name: 'Marta',
                pace: '5:02',
                progress: 0.78,
                rankDelta: 1,
              ),
              SizedBox(height: 12),
              PPLeaderboardRow(
                rank: 2,
                name: 'You',
                pace: '5:08',
                progress: 0.46,
                isSelf: true,
                selfDeltaLabel: '+0:04',
              ),
              SizedBox(height: 12),
              PPLeaderboardRow(
                rank: 5,
                name: 'Rosa',
                pace: '5:12',
                progress: 0.2,
                isDropped: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < tiles.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: 8),
              Expanded(child: tiles[i + 1]),
            ],
          ),
        ],
      ],
    );
  }
}

class _HoldStepperDemo extends StatefulWidget {
  const _HoldStepperDemo();

  @override
  State<_HoldStepperDemo> createState() => _HoldStepperDemoState();
}

class _HoldStepperDemoState extends State<_HoldStepperDemo> {
  static const _step = 0.5;
  static const _min = 0.5;
  static const _max = 42.0;

  double _km = 5.0;

  @override
  Widget build(BuildContext context) {
    return PPStepper(
      valueLabel: _km.toStringAsFixed(2),
      unit: ' km',
      holdToRepeat: true,
      onDecrement: _km > _min
          ? () => setState(() => _km = (_km - _step).clamp(_min, _max))
          : null,
      onIncrement: _km < _max
          ? () => setState(() => _km = (_km + _step).clamp(_min, _max))
          : null,
    );
  }
}
