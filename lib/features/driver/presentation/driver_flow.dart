import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure_message.dart';
import '../../../core/error/failures.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../../tracking/domain/entities/location_access.dart';
import '../../tracking/presentation/controllers/device_location_controller.dart';
import '../../tracking/presentation/location_flow.dart';
import '../../tracking/tracking_providers.dart';
import '../driver_providers.dart';
import 'controllers/driver_mode_controller.dart';

/// Background location only exists on phones; desktop driver mode sends
/// while the app is open.
bool get _platformHasBackgroundMode =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Starting a shift, in the order ADR-004 promises:
/// 1. "While in use" location, with the usual explanation first.
/// 2. Background location, explained separately; declining still starts
///    the shift, which then only sends while the app is open.
/// 3. The shift itself.
///
/// Returns true when the shift started.
Future<bool> startDriverShift(
  BuildContext context,
  WidgetRef ref,
  String vehicleId,
) async {
  if (!await askForLocationAccess(context, ref)) return false;
  final access = await ref.read(checkLocationAccessUseCaseProvider)();
  final blocked = switch (access) {
    LocationAccess.granted => null,
    LocationAccess.serviceDisabled => const LocationServiceDisabledFailure(),
    LocationAccess.deniedForever => const LocationPermissionFailure(
      permanent: true,
    ),
    LocationAccess.notDetermined ||
    LocationAccess.denied => const LocationPermissionFailure(permanent: false),
  };
  if (!context.mounted) return false;
  if (blocked != null) {
    showLocationFailure(context, blocked);
    return false;
  }

  final location = ref.read(driverLocationRepositoryProvider);
  if (_platformHasBackgroundMode && !await location.hasBackgroundAccess()) {
    if (!context.mounted) return false;
    final ask = await _showBackgroundRationale(context);
    if (ask == null) return false; // dismissed: do not start
    if (ask && !await location.requestBackgroundAccess() && context.mounted) {
      _showForegroundOnlyNotice(context);
    }
    ref.invalidate(driverBackgroundAccessProvider);
  }

  final failure = await ref.read(driverModeProvider.notifier).start(vehicleId);
  if (failure != null && context.mounted) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(failure.message(l10n))));
  }
  return failure == null;
}

/// Tells the driver the shift only sends while the app is open, with a
/// shortcut to the app's permission settings.
void _showForegroundOnlyNotice(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  // The snack bar outlives the vehicle step once the shift starts, so its
  // action must not hold that page's ref.
  final container = ProviderScope.containerOf(context, listen: false);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.driverForegroundOnlyBody),
        action: SnackBarAction(
          label: l10n.openSettings,
          onPressed: () => openDriverLocationSettings(container),
        ),
      ),
    );
}

/// Opens the app's permission screen, where "Allow all the time" lives.
Future<void> openDriverLocationSettings(ProviderContainer container) async {
  await container
      .read(deviceLocationControllerProvider.notifier)
      .openSettingsFor(const LocationPermissionFailure(permanent: true));
  container.invalidate(driverBackgroundAccessProvider);
}

/// true: ask for background access; false: start without it;
/// null: dismissed.
Future<bool?> _showBackgroundRationale(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.drive_eta_rounded),
      title: Text(l10n.driverBackgroundTitle),
      content: Text(l10n.driverBackgroundBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.driverOnlyWhileOpen),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.continueLabel),
        ),
      ],
    ),
  );
}

/// A driver's sign out ends the shift first and sends what is left, so the
/// next person to sign in on this phone does not inherit it.
Future<void> signOutDriver(WidgetRef ref) async {
  final auth = ref.read(authControllerProvider.notifier);
  if (ref.read(driverModeProvider).onShift) {
    await ref.read(driverModeProvider.notifier).end();
  }
  await auth.signOut();
}
