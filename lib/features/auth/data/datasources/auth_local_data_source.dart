import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/error/exceptions.dart';
import '../models/session_model.dart';

/// Persists the session in the OS keystore (Keychain / Android Keystore)
/// through `flutter_secure_storage`, never in SharedPreferences.
class AuthLocalDataSource {
  const AuthLocalDataSource(this._storage);
  final FlutterSecureStorage _storage;

  static const _key = 'auth_session';

  Future<void> save(SessionModel session) async {
    try {
      await _storage.write(key: _key, value: jsonEncode(session.toJson()));
    } catch (e) {
      throw CacheException(e);
    }
  }

  Future<SessionModel?> read() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null) return null;
      return SessionModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      // Corrupt entry: treat as signed out rather than crashing on launch.
      await clear();
      return null;
    } catch (e) {
      throw CacheException(e);
    }
  }

  Future<String?> readToken() async => (await read())?.token;

  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } catch (e) {
      throw CacheException(e);
    }
  }
}
