import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/domain/entities/user_session.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/driver/presentation/controllers/driver_mode_controller.dart';
import 'app_routes.dart';

part 'app_gate.g.dart';

/// Which part of the app the user may see. The router redirects on it.
enum AppGate {
  /// Admin or driver sign in.
  signedOut,

  /// Map, history, zones and settings.
  admin,

  /// A driver whose saved shift is still being read.
  driverRestoring,

  /// A signed-in driver who has not picked a vehicle yet: the second step
  /// of the driver sign in.
  driverChoosingVehicle,

  /// A driver on shift: the drive screen.
  driverOnShift,
}

/// Derives the [AppGate] from the session and, for drivers, the shift.
///
/// Driver mode is watched only while a driver is signed in. So it runs
/// exactly then, whichever screen is open, and an admin never records or
/// uploads anything. Signing out disposes it: GPS and uploads stop.
@Riverpod(keepAlive: true)
AppGate appGate(Ref ref) {
  final role = ref.watch(authControllerProvider.select((s) => s.session?.role));
  switch (role) {
    case null:
      return AppGate.signedOut;
    case UserRole.admin:
      return AppGate.admin;
    case UserRole.driver:
      final (restoring, onShift) = ref.watch(
        driverModeProvider.select((d) => (d.restoring, d.onShift)),
      );
      if (restoring) return AppGate.driverRestoring;
      return onShift ? AppGate.driverOnShift : AppGate.driverChoosingVehicle;
  }
}

/// Where [location] should go for [gate], or null to stay. [driverSignIn]
/// says which sign in a signed-out user returns to.
String? redirectFor(
  AppGate gate,
  String location, {
  required bool driverSignIn,
}) {
  bool under(String path) => location == path || location.startsWith('$path/');
  final atSignIn = location == AppRoutes.login || under(AppRoutes.driverLogin);
  return switch (gate) {
    AppGate.signedOut =>
      atSignIn
          ? null
          : driverSignIn
          ? AppRoutes.driverLogin
          : AppRoutes.login,
    AppGate.admin => atSignIn || under(AppRoutes.drive) ? AppRoutes.map : null,
    AppGate.driverChoosingVehicle =>
      location == AppRoutes.driverLogin ? null : AppRoutes.driverLogin,
    // Stay on the driver sign in while the shift is read, so a driver with
    // no shift does not flash the drive screen.
    AppGate.driverRestoring =>
      under(AppRoutes.drive) || location == AppRoutes.driverLogin
          ? null
          : AppRoutes.drive,
    AppGate.driverOnShift => under(AppRoutes.drive) ? null : AppRoutes.drive,
  };
}
