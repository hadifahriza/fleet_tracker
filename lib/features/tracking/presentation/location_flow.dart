import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure_message.dart';
import '../../../core/error/failures.dart';
import '../../../core/utils/geo.dart';
import '../../../l10n/app_localizations.dart';
import 'controllers/device_location_controller.dart';
import 'widgets/location_rationale_dialog.dart';

/// Explanation first, then the OS prompt. Returns false if the user backed
/// out at the explanation.
Future<bool> askForLocationAccess(BuildContext context, WidgetRef ref) async {
  final controller = ref.read(deviceLocationControllerProvider.notifier);
  if (!await controller.needsRationale()) return true;
  if (!context.mounted || !await showLocationRationale(context)) return false;
  await controller.requestAccess();
  return true;
}

/// Full "show my location" flow. Returns the position, or null after showing
/// the user what went wrong and how to fix it.
Future<GeoPoint?> locateDevice(BuildContext context, WidgetRef ref) async {
  if (!await askForLocationAccess(context, ref)) return null;
  final result = await ref
      .read(deviceLocationControllerProvider.notifier)
      .locate();
  if (!context.mounted) return null;
  return result.match((failure) {
    showLocationFailure(context, ref, failure);
    return null;
  }, (point) => point);
}

void showLocationFailure(BuildContext context, WidgetRef ref, Failure failure) {
  final l10n = AppLocalizations.of(context);
  final fixable =
      failure is LocationServiceDisabledFailure ||
      (failure is LocationPermissionFailure && failure.permanent);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(failure.message(l10n)),
        action: fixable
            ? SnackBarAction(
                label: failure is LocationServiceDisabledFailure
                    ? l10n.turnOnLocation
                    : l10n.openSettings,
                onPressed: () => ref
                    .read(deviceLocationControllerProvider.notifier)
                    .openSettingsFor(failure),
              )
            : null,
      ),
    );
}
