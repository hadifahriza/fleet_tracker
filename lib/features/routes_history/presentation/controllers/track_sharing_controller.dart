import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/share_anchor.dart';
import '../../../vehicles/domain/entities/vehicle.dart';
import '../../../vehicles/vehicles_providers.dart';
import '../../domain/entities/track_export.dart';
import '../../routes_history_providers.dart';
import 'route_history_controller.dart';

part 'track_sharing_controller.g.dart';

/// Whether this build can make share links (a fleet server, simulator off).
@riverpod
bool canCreateShareLinks(Ref ref) =>
    ref.watch(createShareLinkUseCaseProvider) != null;

/// Exports and share links for the route on the history screen. The state
/// is true while one is in progress, so the menu cannot start a second.
@riverpod
class TrackSharing extends _$TrackSharing {
  @override
  bool build() => false;

  /// The vehicle's name and plate go into the file; without the registry
  /// the id stands in for both.
  Future<Vehicle> _vehicle(String id) async {
    try {
      for (final v in await ref.read(vehicleListProvider.future)) {
        if (v.id == id) return v;
      }
    } on Object {
      // Fall through: an export should not fail over a name.
    }
    return Vehicle(id: id, name: id, plateNumber: '');
  }

  /// Shares the loaded route as a file. Returns the failure to show, or
  /// null on success or a dismissed sheet.
  Future<Failure?> export(TrackFormat format, {ShareAnchor? anchor}) =>
      _busy(() async {
        final selection = ref.read(historySelectionControllerProvider);
        final route = ref.read(currentRouteProvider).value;
        final id = selection.vehicleId;
        if (id == null || route == null) {
          return const ValidationFailure(ValidationIssue.emptyTrack);
        }
        final vehicle = await _vehicle(id);
        final result = await ref.read(exportTrackUseCaseProvider)(
          format,
          vehicle,
          selection.range,
          route,
          anchor: anchor,
        );
        return result.getLeft().toNullable();
      });

  /// Asks the server for a link to the selected vehicle and range.
  Future<Either<Failure, ShareLink>> createLink(
    ShareLinkValidity validity,
  ) async {
    final useCase = ref.read(createShareLinkUseCaseProvider);
    final id = ref.read(historySelectionControllerProvider).vehicleId;
    if (useCase == null || id == null || state) {
      return const Left(UnexpectedFailure('Share links unavailable'));
    }
    state = true;
    final result = await useCase(
      id,
      ref.read(historySelectionControllerProvider).range,
      validity,
    );
    if (ref.mounted) state = false;
    return result;
  }

  /// Opens the share sheet with a link's [message].
  Future<Failure?> shareMessage(String message, {ShareAnchor? anchor}) async {
    final useCase = ref.read(shareLinkMessageUseCaseProvider);
    if (useCase == null) return null;
    final result = await useCase(message, anchor: anchor);
    return result.getLeft().toNullable();
  }

  Future<Failure?> _busy(Future<Failure?> Function() body) async {
    if (state) return null;
    state = true;
    try {
      return await body();
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
