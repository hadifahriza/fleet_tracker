/// What a signed-in user can do in the app.
enum UserRole {
  /// Watches the fleet: live map, history, reports, zones.
  admin,

  /// Drives one vehicle and sends its location while on shift.
  driver,
}

/// An authenticated admin or driver. The token itself is deliberately not
/// part of the entity: only the data layer (secure storage, HTTP headers)
/// ever needs it.
class UserSession {
  const UserSession({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.role,
    required this.expiresAt,
  });

  final String userId;
  final String email;
  final String displayName;

  /// Decided by the server (or the demo accounts), never by the client.
  final UserRole role;
  final DateTime expiresAt;

  bool get isDriver => role == UserRole.driver;

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);
}
