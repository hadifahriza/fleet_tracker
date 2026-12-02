import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/core_providers.dart';
import '../../../../core/utils/time_range.dart';
import '../../domain/entities/geofence.dart';
import '../../domain/entities/geofence_event.dart';
import '../../geofence_providers.dart';
import 'geofence_monitor.dart';

part 'geofence_list_controller.g.dart';

/// All zones, kept up to date by the database. Failures surface as
/// `AsyncError` whose error is a domain `Failure`.
@riverpod
Stream<List<Geofence>> geofenceList(Ref ref) => ref
    .watch(watchGeofencesUseCaseProvider)
    .call()
    .map((result) => result.fold((failure) => throw failure, (z) => z));

/// One zone by id, or null once the list has loaded and it is not there.
@riverpod
AsyncValue<Geofence?> geofenceById(Ref ref, String id) =>
    ref.watch(geofenceListProvider).whenData((zones) {
      for (final z in zones) {
        if (z.id == id) return z;
      }
      return null;
    });

/// Today's enter/exit log, newest first. Reloads whenever the live monitor
/// records new events.
@riverpod
Future<List<GeofenceEvent>> todayGeofenceEvents(Ref ref) async {
  ref.watch(geofenceMonitorProvider);
  final now = ref.watch(clockProvider)();
  final result = await ref.watch(getGeofenceEventsUseCaseProvider)(
    TimeRange.today(now),
  );
  return result.fold(
    (failure) => throw failure,
    (events) => events.reversed.toList(),
  );
}
