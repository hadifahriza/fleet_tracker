import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../controllers/route_history_controller.dart';

/// Trip summary plus playback controls (play/pause, scrubber, speed).
class ReplayPanel extends ConsumerWidget {
  const ReplayPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final replay = ref.watch(replayControllerProvider);
    final route = ref.watch(currentRouteProvider).value;
    final frame = ref.watch(replayFrameProvider);
    if (replay == null || route == null || frame == null) {
      return const SizedBox.shrink();
    }
    final controller = ref.read(replayControllerProvider.notifier);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final km = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 1,
    ).format(route.summary.totalDistanceKm);
    final time = DateFormat.Hms(locale).format(replay.cursor);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.m,
          AppSpacing.m,
          AppSpacing.m,
          AppSpacing.s,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _Stat(label: l10n.distanceLabel, value: l10n.distanceValue(km)),
                _Stat(
                  label: l10n.tripsLabel,
                  value: '${route.summary.trips.length}',
                ),
                _Stat(
                  label: l10n.stopsLabel,
                  value: '${route.summary.stops.length}',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Row(
              children: [
                IconButton.filled(
                  tooltip: replay.isPlaying ? l10n.pause : l10n.play,
                  onPressed: controller.togglePlay,
                  icon: Icon(
                    replay.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: replay.progress.clamp(0, 1),
                    onChangeStart: (_) => controller.pause(),
                    onChanged: controller.seek,
                    semanticFormatterCallback: (_) => time,
                    label: time,
                  ),
                ),
                TextButton(
                  onPressed: controller.cycleSpeed,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(56, AppSpacing.minTouchTarget),
                  ),
                  child: Text(
                    '${replay.speed}×',
                    semanticsLabel: l10n.playbackSpeed(replay.speed),
                  ),
                ),
              ],
            ),
            Text(
              '$time · ${l10n.speedValue(frame.speedKmh.round())}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(value, style: theme.textTheme.titleMedium),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
