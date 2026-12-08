/// Every way a use case can fail, as seen by the domain.
///
/// Sealed so the presentation layer is forced (by the compiler) to map each
/// case to a user-friendly message. Data-layer exceptions never leak past a
/// repository; they are converted into one of these.
sealed class Failure implements Exception {
  const Failure();
}

/// The device is offline or the server could not be reached.
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// The server answered with an unexpected status.
final class ServerFailure extends Failure {
  const ServerFailure([this.statusCode]);
  final int? statusCode;
}

/// Email/password pair was rejected.
final class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure();
}

/// The credentials were right, but for the other kind of account: a driver
/// on the admin sign in, or an admin on the driver sign in.
final class WrongAccountTypeFailure extends Failure {
  const WrongAccountTypeFailure({required this.isDriverAccount});

  /// True when the account belongs to a driver (so the admin sign in
  /// refused it).
  final bool isDriverAccount;
}

/// The stored session expired or the server rejected the token.
final class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure();
}

/// Reading or writing local storage failed.
final class CacheFailure extends Failure {
  const CacheFailure();
}

/// Live tracking was requested but no realtime server is configured and the
/// simulator is off.
final class RealtimeNotConfiguredFailure extends Failure {
  const RealtimeNotConfiguredFailure();
}

/// Device location services (GPS) are switched off.
final class LocationServiceDisabledFailure extends Failure {
  const LocationServiceDisabledFailure();
}

/// The user refused location permission. [permanent] means the OS will no
/// longer show the prompt and the user must go to system settings.
final class LocationPermissionFailure extends Failure {
  const LocationPermissionFailure({required this.permanent});
  final bool permanent;
}

/// A file could not be written or handed to the system share sheet (for
/// example, a platform without file sharing).
final class ExportFailure extends Failure {
  const ExportFailure([this.cause]);
  final Object? cause;
}

/// Input rejected by a use case before any I/O happened.
final class ValidationFailure extends Failure {
  const ValidationFailure(this.issue);
  final ValidationIssue issue;
}

enum ValidationIssue {
  emptyEmail,
  invalidEmail,
  emptyPassword,
  invalidTimeRange,
  timeRangeTooLong,
  vehicleCountOutOfRange,
  emptyGeofenceName,
  geofenceRadiusOutOfRange,
  polygonTooFewVertices,
  polygonSelfIntersecting,
  reportDayInFuture,
  emptyStopName,
  assignDayInPast,
  tooManyStops,
  emptyTrack,
}

/// Anything we did not anticipate. Logged, then shown as a generic message.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([this.cause]);
  final Object? cause;
}
