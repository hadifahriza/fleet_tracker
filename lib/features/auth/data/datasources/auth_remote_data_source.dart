import 'dart:math';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/session_model.dart';

abstract interface class AuthRemoteDataSource {
  /// Throws [UnauthorizedException] for wrong credentials.
  Future<SessionModel> signIn(String email, String password);
}

/// `POST /auth/login {"email","password"}` -> [SessionModel].
class HttpAuthRemoteDataSource implements AuthRemoteDataSource {
  const HttpAuthRemoteDataSource(this._client);
  final ApiClient _client;

  @override
  Future<SessionModel> signIn(String email, String password) async {
    final json = await _client.post(
      '/auth/login',
      body: {'email': email, 'password': password},
      auth: false,
    );
    return SessionModel.fromJson(json as Map<String, dynamic>);
  }
}

/// Offline login used when `API_BASE_URL` is empty, so the project runs with
/// zero backend setup. Accepts exactly one account from `env/<flavor>.env`.
class DemoAuthRemoteDataSource implements AuthRemoteDataSource {
  DemoAuthRemoteDataSource({
    required this.email,
    required this.password,
    DateTime Function() clock = DateTime.now,
    Random? random,
  }) : _clock = clock,
       _random = random ?? Random.secure();

  final String email;
  final String password;
  final DateTime Function() _clock;
  final Random _random;

  @override
  Future<SessionModel> signIn(String email, String password) async {
    // Simulate a short network round trip so loading states are visible.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (email.toLowerCase() != this.email.toLowerCase() ||
        password != this.password) {
      throw const UnauthorizedException();
    }
    final token = List.generate(
      32,
      (_) => _random.nextInt(16).toRadixString(16),
    ).join();
    return SessionModel(
      token: 'demo-$token',
      userId: 'demo-admin',
      email: this.email,
      displayName: 'Fleet Admin',
      expiresAt: _clock().add(const Duration(hours: 12)),
    );
  }
}
