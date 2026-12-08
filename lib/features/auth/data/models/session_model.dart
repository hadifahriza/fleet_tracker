import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/user_session.dart';

part 'session_model.freezed.dart';
part 'session_model.g.dart';

/// Response of `POST /auth/login`, also the JSON persisted in secure storage.
@freezed
abstract class SessionModel with _$SessionModel {
  const factory SessionModel({
    required String token,
    required String userId,
    required String email,
    required String displayName,
    required DateTime expiresAt,

    /// `admin` or `driver`. Sessions stored before roles existed have none
    /// and were admins.
    @Default('admin') String role,
  }) = _SessionModel;

  const SessionModel._();

  factory SessionModel.fromJson(Map<String, dynamic> json) =>
      _$SessionModelFromJson(json);

  /// Throws [FormatException] for a role this app does not know, rather
  /// than guessing (an unknown role must not become an admin).
  UserSession toEntity() => UserSession(
    userId: userId,
    email: email,
    displayName: displayName,
    role: switch (role) {
      'admin' => UserRole.admin,
      'driver' => UserRole.driver,
      _ => throw FormatException('Unknown role', role),
    },
    expiresAt: expiresAt.toLocal(),
  );
}
