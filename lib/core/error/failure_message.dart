import '../../l10n/app_localizations.dart';
import '../constants/app_constants.dart';
import 'failures.dart';

/// Maps a domain [Failure] to text a fleet admin can act on. Never shows a
/// stack trace or raw exception.
extension FailureMessage on Failure {
  String message(AppLocalizations l10n) => switch (this) {
    NetworkFailure() => l10n.errorNetwork,
    ServerFailure() => l10n.errorServer,
    InvalidCredentialsFailure() => l10n.errorInvalidCredentials,
    WrongAccountTypeFailure(isDriverAccount: true) => l10n.errorDriverAccount,
    WrongAccountTypeFailure(isDriverAccount: false) => l10n.errorAdminAccount,
    SessionExpiredFailure() => l10n.errorSessionExpired,
    CacheFailure() => l10n.errorCache,
    ExportFailure() => l10n.errorExport,
    RealtimeNotConfiguredFailure() => l10n.errorRealtimeNotConfigured,
    LocationServiceDisabledFailure() => l10n.errorLocationServiceDisabled,
    LocationPermissionFailure(:final permanent) =>
      permanent
          ? l10n.errorLocationPermissionPermanent
          : l10n.errorLocationPermission,
    ValidationFailure(:final issue) => switch (issue) {
      ValidationIssue.emptyEmail => l10n.validationEmptyEmail,
      ValidationIssue.invalidEmail => l10n.validationInvalidEmail,
      ValidationIssue.emptyPassword => l10n.validationEmptyPassword,
      ValidationIssue.invalidTimeRange => l10n.validationInvalidTimeRange,
      ValidationIssue.timeRangeTooLong => l10n.validationTimeRangeTooLong,
      ValidationIssue.vehicleCountOutOfRange =>
        l10n.validationVehicleCountOutOfRange,
      ValidationIssue.emptyGeofenceName => l10n.validationEmptyGeofenceName,
      ValidationIssue.geofenceRadiusOutOfRange =>
        l10n.validationGeofenceRadiusOutOfRange,
      ValidationIssue.polygonTooFewVertices =>
        l10n.validationPolygonTooFewVertices,
      ValidationIssue.polygonSelfIntersecting =>
        l10n.validationPolygonSelfIntersecting,
      ValidationIssue.reportDayInFuture => l10n.validationReportDayInFuture,
      ValidationIssue.emptyStopName => l10n.validationEmptyStopName,
      ValidationIssue.assignDayInPast => l10n.validationAssignDayInPast,
      ValidationIssue.emptyTrack => l10n.validationEmptyTrack,
      ValidationIssue.tooManyStops => l10n.validationTooManyStops(
        AppConstants.maxStopsPerRound,
      ),
    },
    UnexpectedFailure() => l10n.errorUnexpected,
  };
}

/// Converts anything thrown by a provider into a [Failure] for display.
Failure asFailure(Object error) =>
    error is Failure ? error : UnexpectedFailure(error);
