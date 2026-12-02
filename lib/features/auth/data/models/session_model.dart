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
  }) = _SessionModel;

  const SessionModel._();

  factory SessionModel.fromJson(Map<String, dynamic> json) =>
      _$SessionModelFromJson(json);

  UserSession toEntity() => UserSession(
    userId: userId,
    email: email,
    displayName: displayName,
    expiresAt: expiresAt.toLocal(),
  );
}
