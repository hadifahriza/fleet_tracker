import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/core_providers.dart';
import '../../core/network/api_client.dart';
import 'data/datasources/auth_local_data_source.dart';
import 'data/datasources/auth_remote_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/entities/user_session.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/get_current_session.dart';
import 'domain/usecases/sign_in.dart';
import 'domain/usecases/sign_out.dart';

part 'auth_providers.g.dart';

// Dependency wiring for the auth feature.

@Riverpod(keepAlive: true)
AuthLocalDataSource authLocalDataSource(Ref ref) =>
    AuthLocalDataSource(ref.watch(secureStorageProvider));

/// Authenticated Dio-based REST client, or null when no `API_BASE_URL` is
/// configured. Lives here because auth owns the token.
@Riverpod(keepAlive: true)
ApiClient? apiClient(Ref ref) {
  final config = ref.watch(appConfigProvider);
  if (config.apiBaseUrl.isEmpty) return null;
  final client = ApiClient.create(
    baseUrl: config.apiBaseUrl,
    readToken: ref.watch(authLocalDataSourceProvider).readToken,
  );
  ref.onDispose(client.close);
  return client;
}

@Riverpod(keepAlive: true)
AuthRemoteDataSource authRemoteDataSource(Ref ref) {
  final config = ref.watch(appConfigProvider);
  final api = ref.watch(apiClientProvider);
  if (api != null) return AuthRemoteDataSourceImpl(api);
  return DemoAuthRemoteDataSource(
    accounts: [
      DemoAccount(
        email: config.demoEmail,
        password: config.demoPassword,
        role: 'admin',
        userId: 'demo-admin',
        displayName: 'Fleet Admin',
      ),
      DemoAccount(
        email: config.demoDriverEmail,
        password: config.demoDriverPassword,
        role: 'driver',
        userId: 'demo-driver',
        displayName: 'Demo Driver',
      ),
    ],
    clock: ref.watch(clockProvider),
  );
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => AuthRepositoryImpl(
  remote: ref.watch(authRemoteDataSourceProvider),
  local: ref.watch(authLocalDataSourceProvider),
);

@Riverpod(keepAlive: true)
SignIn signInUseCase(Ref ref) => SignIn(ref.watch(authRepositoryProvider));

@Riverpod(keepAlive: true)
SignOut signOutUseCase(Ref ref) => SignOut(ref.watch(authRepositoryProvider));

@Riverpod(keepAlive: true)
GetCurrentSession getCurrentSessionUseCase(Ref ref) => GetCurrentSession(
  ref.watch(authRepositoryProvider),
  clock: ref.watch(clockProvider),
);

/// Session restored before `runApp` (see `bootstrap.dart`), so the router
/// knows on the very first frame whether to show login or the map.
@Riverpod(keepAlive: true)
UserSession? initialSession(Ref ref) => null;
