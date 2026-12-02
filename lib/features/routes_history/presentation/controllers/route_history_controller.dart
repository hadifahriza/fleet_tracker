import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/core_providers.dart';
import '../../../../core/utils/time_range.dart';
import '../../domain/entities/replay_frame.dart';
import '../../domain/entities/route_history.dart';
import '../../routes_history_providers.dart';

part 'route_history_controller.g.dart';

enum RangePreset { today, last24Hours, day }

/// What the user picked on the history screen.
class HistorySelection {
  const HistorySelection({
    required this.preset,
    required this.range,
    this.vehicleId,
  });

  final String? vehicleId;
  final RangePreset preset;

  /// Fixed when picked, so "last 24 h" does not drift (and refetch) every
  /// time the provider rebuilds.
  final TimeRange range;

  HistorySelection copyWith({
    String? vehicleId,
    RangePreset? preset,
    TimeRange? range,
  }) => HistorySelection(
    vehicleId: vehicleId ?? this.vehicleId,
    preset: preset ?? this.preset,
    range: range ?? this.range,
  );
}

@Riverpod(keepAlive: true)
class HistorySelectionController extends _$HistorySelectionController {
  @override
  HistorySelection build() {
    final now = ref.watch(clockProvider)();
    return HistorySelection(
      preset: RangePreset.last24Hours,
      range: TimeRange.last24Hours(now),
    );
  }

  void selectVehicle(String vehicleId) {
    if (vehicleId == state.vehicleId) return;
    state = state.copyWith(vehicleId: vehicleId);
  }

  void selectPreset(RangePreset preset, {DateTime? day}) {
    final now = ref.read(clockProvider)();
    final range = switch (preset) {
      RangePreset.today => TimeRange.today(now),
      RangePreset.last24Hours => TimeRange.last24Hours(now),
      RangePreset.day => _clampToNow(TimeRange.day(day ?? now), now),
    };
    state = state.copyWith(preset: preset, range: range);
  }

  static TimeRange _clampToNow(TimeRange range, DateTime now) =>
      range.end.isAfter(now) ? TimeRange(range.start, now) : range;
}

/// The route for the current selection; null until a vehicle is picked.
@riverpod
Future<RouteHistory?> currentRoute(Ref ref) async {
  final selection = ref.watch(historySelectionControllerProvider);
  final vehicleId = selection.vehicleId;
  if (vehicleId == null) return null;
  final result = await ref.watch(getRouteHistoryUseCaseProvider)(
    vehicleId,
    selection.range,
  );
  return result.fold((failure) => throw failure, (route) => route);
}

class ReplayState {
  const ReplayState({
    required this.start,
    required this.end,
    required this.cursor,
    this.isPlaying = false,
    this.speed = 60,
  });

  final DateTime start;
  final DateTime end;
  final DateTime cursor;
  final bool isPlaying;

  /// Replay seconds per real second.
  final int speed;

  /// 0..1, for the slider.
  double get progress {
    final total = end.difference(start).inMilliseconds;
    return total == 0 ? 0 : cursor.difference(start).inMilliseconds / total;
  }

  ReplayState copyWith({DateTime? cursor, bool? isPlaying, int? speed}) =>
      ReplayState(
        start: start,
        end: end,
        cursor: cursor ?? this.cursor,
        isPlaying: isPlaying ?? this.isPlaying,
        speed: speed ?? this.speed,
      );
}

/// Playback clock for the replay. Null while there is nothing to play.
///
/// Advances on a ~30 fps timer using real elapsed time, so playback speed
/// stays correct even when frames are dropped.
@riverpod
class ReplayController extends _$ReplayController {
  /// 1 min, 5 min and 20 min of route per second: a full day plays in
  /// 24 min, ~5 min or ~72 s.
  static const speeds = [60, 300, 1200];

  Timer? _timer;
  final Stopwatch _stopwatch = Stopwatch();

  @override
  ReplayState? build() {
    ref.onDispose(_stopTimer);
    final route = ref.watch(currentRouteProvider).value;
    _stopTimer();
    if (route == null || route.isEmpty) return null;
    final start = route.points.first.recordedAt;
    return ReplayState(
      start: start,
      end: route.points.last.recordedAt,
      cursor: start,
    );
  }

  void play() {
    final s = state;
    if (s == null || s.isPlaying) return;
    // Restart from the beginning when play is pressed at the end.
    final cursor = s.cursor.isBefore(s.end) ? s.cursor : s.start;
    state = s.copyWith(cursor: cursor, isPlaying: true);
    _stopwatch
      ..reset()
      ..start();
    _timer = Timer.periodic(const Duration(milliseconds: 33), (_) => _tick());
  }

  void pause() {
    _stopTimer();
    final s = state;
    if (s != null) state = s.copyWith(isPlaying: false);
  }

  void togglePlay() => (state?.isPlaying ?? false) ? pause() : play();

  /// Jumps to [progress] (0..1) along the route.
  void seek(double progress) {
    final s = state;
    if (s == null) return;
    final total = s.end.difference(s.start).inMilliseconds;
    state = s.copyWith(
      cursor: s.start.add(
        Duration(milliseconds: (total * progress.clamp(0, 1)).round()),
      ),
    );
  }

  void cycleSpeed() {
    final s = state;
    if (s == null) return;
    final next = speeds[(speeds.indexOf(s.speed) + 1) % speeds.length];
    state = s.copyWith(speed: next);
  }

  void _tick() {
    final s = state;
    if (s == null) return _stopTimer();
    final elapsed = _stopwatch.elapsedMicroseconds;
    _stopwatch
      ..reset()
      ..start();
    final next = s.cursor.add(Duration(microseconds: elapsed * s.speed));
    if (next.isBefore(s.end)) {
      state = s.copyWith(cursor: next);
    } else {
      _stopTimer();
      state = s.copyWith(cursor: s.end, isPlaying: false);
    }
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    _stopwatch.stop();
  }
}

/// Interpolated marker for the current replay time.
@riverpod
ReplayFrame? replayFrame(Ref ref) {
  final route = ref.watch(currentRouteProvider).value;
  final cursor = ref.watch(
    replayControllerProvider.select((ReplayState? s) => s?.cursor),
  );
  if (route == null || route.isEmpty || cursor == null) return null;
  return ref.watch(interpolateReplayFrameUseCaseProvider)(route.points, cursor);
}
