// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SessionModel _$SessionModelFromJson(Map<String, dynamic> json) =>
    _SessionModel(
      token: json['token'] as String,
      userId: json['user_id'] as String,
      email: json['email'] as String,
      displayName: json['display_name'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String),
      role: json['role'] as String? ?? 'admin',
    );

Map<String, dynamic> _$SessionModelToJson(_SessionModel instance) =>
    <String, dynamic>{
      'token': instance.token,
      'user_id': instance.userId,
      'email': instance.email,
      'display_name': instance.displayName,
      'expires_at': instance.expiresAt.toIso8601String(),
      'role': instance.role,
    };
