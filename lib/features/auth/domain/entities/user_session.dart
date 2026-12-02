/// An authenticated admin or driver. The token itself is deliberately not
/// part of the entity: only the data layer (secure storage, HTTP headers)
/// ever needs it.
class UserSession {
  const UserSession({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.expiresAt,
  });

  final String userId;
  final String email;
  final String displayName;
  final DateTime expiresAt;

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);
}
