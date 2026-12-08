import 'dart:math';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/session_model.dart';

abstract interface class AuthRemoteDataSource {
  /// Throws [UnauthorizedException] for wrong credentials.
  Future<SessionModel> signIn(String email, String password);
}

/// `POST /auth/login {"email","password"}` -> [SessionModel], whose `role`
/// says whether the account is an admin or a driver.
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._client);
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

/// One account accepted by [DemoAuthRemoteDataSource].
class DemoAccount {
  const DemoAccount({
    required this.email,
    required this.password,
    required this.role,
    required this.userId,
    required this.displayName,
  });

  final String email;
  final String password;

  /// `admin` or `driver`, as the real server would send it.
  final String role;
  final String userId;
  final String displayName;
}

/// Offline login used when `API_BASE_URL` is empty, so the project runs with
/// zero backend setup. Accepts the demo accounts from `env/<flavor>.env`:
/// one admin and one driver.
class DemoAuthRemoteDataSource implements AuthRemoteDataSource {
  DemoAuthRemoteDataSource({
    required this.accounts,
    DateTime Function() clock = DateTime.now,
    Random? random,
  }) : _clock = clock,
       _random = random ?? Random.secure();

  final List<DemoAccount> accounts;
  final DateTime Function() _clock;
  final Random _random;

  @override
  Future<SessionModel> signIn(String email, String password) async {
    // Simulate a short network round trip so loading states are visible.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final account = accounts
        .where(
          (a) =>
              a.email.toLowerCase() == email.toLowerCase() &&
              a.password == password,
        )
        .firstOrNull;
    if (account == null) throw const UnauthorizedException();
    final token = List.generate(
      32,
      (_) => _random.nextInt(16).toRadixString(16),
    ).join();
    return SessionModel(
      token: 'demo-$token',
      userId: account.userId,
      email: account.email,
      displayName: account.displayName,
      role: account.role,
      expiresAt: _clock().add(const Duration(hours: 12)),
    );
  }
}
