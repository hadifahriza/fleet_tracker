import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/failures.dart';
import '../../auth_providers.dart';
import '../../domain/entities/user_session.dart';

part 'auth_controller.g.dart';

class AuthState {
  const AuthState({this.session, this.isSubmitting = false, this.failure});

  final UserSession? session;
  final bool isSubmitting;

  /// Last sign-in failure, shown under the form until the next attempt.
  final Failure? failure;

  bool get isSignedIn => session != null;
}

/// Owns the signed-in state. The router listens to [AuthState.isSignedIn]
/// to move between login and the app.
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  AuthState build() => AuthState(session: ref.watch(initialSessionProvider));

  Future<void> signIn({required String email, required String password}) async {
    if (state.isSubmitting) return;
    state = AuthState(session: state.session, isSubmitting: true);
    final result = await ref.read(signInUseCaseProvider)(
      email: email,
      password: password,
    );
    state = result.fold(
      (failure) => AuthState(failure: failure),
      (session) => AuthState(session: session),
    );
  }

  Future<void> signOut() async {
    await ref.read(signOutUseCaseProvider)();
    state = const AuthState();
  }

  /// Called when any request reports the token is no longer valid.
  Future<void> onSessionExpired() async {
    await ref.read(signOutUseCaseProvider)();
    state = const AuthState(failure: SessionExpiredFailure());
  }
}
