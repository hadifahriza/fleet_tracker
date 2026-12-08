import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/core_providers.dart';
import '../../../../core/error/failures.dart';
import '../../dispatch_providers.dart';
import '../../domain/entities/stop_draft.dart';

part 'stop_assignment_controller.g.dart';

/// The round being edited for one vehicle and day.
class StopAssignmentState {
  const StopAssignmentState({
    required this.day,
    this.loading = true,
    this.loadFailure,
    this.saved = const [],
    this.stops = const [],
    this.saving = false,
  });

  /// Midnight of the day being edited.
  final DateTime day;
  final bool loading;

  /// The round could not be read; nothing can be edited until it is.
  final Failure? loadFailure;

  /// The round as the server last returned it.
  final List<StopDraft> saved;

  /// The round as edited, in visiting order.
  final List<StopDraft> stops;
  final bool saving;

  /// There are edits that are not saved yet.
  bool get dirty => !listEquals(saved, stops);

  StopAssignmentState copyWith({
    bool? loading,
    Failure? Function()? loadFailure,
    List<StopDraft>? saved,
    List<StopDraft>? stops,
    bool? saving,
  }) => StopAssignmentState(
    day: day,
    loading: loading ?? this.loading,
    loadFailure: loadFailure != null ? loadFailure() : this.loadFailure,
    saved: saved ?? this.saved,
    stops: stops ?? this.stops,
    saving: saving ?? this.saving,
  );
}

/// Edits one vehicle's stops, a day at a time, from today onwards.
///
/// Edits stay local until [save], so an admin can reorder freely and the
/// driver never sees a half-made round.
@riverpod
class StopAssignment extends _$StopAssignment {
  @override
  StopAssignmentState build(String vehicleId) {
    final now = ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    unawaited(_fetch(today));
    return StopAssignmentState(day: today);
  }

  DateTime get _today {
    final now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  /// Today can be edited, earlier days cannot.
  bool get canGoBack => state.day.isAfter(_today);

  /// Moves [days] days and loads that round, dropping unsaved edits (the
  /// page asks first). Never goes before today.
  Future<void> shiftDay(int days) async {
    final target = DateTime(
      state.day.year,
      state.day.month,
      state.day.day + days,
    );
    if (target.isBefore(_today)) return;
    state = StopAssignmentState(day: target);
    await _fetch(target);
  }

  Future<void> retry() async {
    state = StopAssignmentState(day: state.day);
    await _fetch(state.day);
  }

  Future<void> _fetch(DateTime day) async {
    final result = await ref.read(getAssignedStopsUseCaseProvider)(
      vehicleId,
      day,
    );
    if (!ref.mounted || state.day != day) return;
    state = switch (result) {
      Left(:final value) => state.copyWith(
        loading: false,
        loadFailure: () => value,
      ),
      Right(:final value) => state.copyWith(
        loading: false,
        saved: value,
        stops: value,
      ),
    };
  }

  void add(StopDraft stop) =>
      state = state.copyWith(stops: [...state.stops, stop]);

  void removeAt(int index) =>
      state = state.copyWith(stops: [...state.stops]..removeAt(index));

  /// Same arguments as `ReorderableListView.onReorder`: [newIndex] counts
  /// the item being moved, so moving down lands one place early.
  void reorder(int oldIndex, int newIndex) {
    final stops = [...state.stops];
    final item = stops.removeAt(oldIndex);
    stops.insert(newIndex > oldIndex ? newIndex - 1 : newIndex, item);
    state = state.copyWith(stops: stops);
  }

  /// Sends the round. Returns the failure, or null when saved.
  Future<Failure?> save() async {
    final day = state.day;
    state = state.copyWith(saving: true);
    final result = await ref.read(saveAssignedStopsUseCaseProvider)(
      vehicleId,
      day,
      state.stops,
    );
    if (!ref.mounted) return result.getLeft().toNullable();
    switch (result) {
      case Left(:final value):
        state = state.copyWith(saving: false);
        return value;
      case Right(:final value):
        if (state.day == day) {
          state = state.copyWith(saving: false, saved: value, stops: value);
        }
        return null;
    }
  }
}
