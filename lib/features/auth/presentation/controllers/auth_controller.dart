import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/failures.dart';
import '../../auth_providers.dart';
import '../../domain/entities/user_session.dart';

part 'auth_controller.g.dart';

class AuthState {
  const AuthState({
    this.session,
    this.isSubmitting = false,
    this.failure,
    this.role = UserRole.admin,
  });

  final UserSession? session;
  final bool isSubmitting;

  /// Last sign-in failure, shown under the form until the next attempt.
  final Failure? failure;

  /// Which sign in the user is on: the role of the last attempt or the
  /// last session. After signing out (or an expired session) the router
  /// returns to this sign in, and only that page shows [failure].
  final UserRole role;

  bool get isSignedIn => session != null;
}

/// Owns the signed-in state. The router listens to it to move between the
/// sign in pages and the admin or driver app.
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  AuthState build() {
    final session = ref.watch(initialSessionProvider);
    return AuthState(session: session, role: session?.role ?? UserRole.admin);
  }

  Future<void> signIn({
    required String email,
    required String password,
    required UserRole as,
  }) async {
    if (state.isSubmitting) return;
    state = AuthState(session: state.session, isSubmitting: true, role: as);
    final result = await ref.read(signInUseCaseProvider)(
      email: email,
      password: password,
      as: as,
    );
    state = result.fold(
      (failure) => AuthState(failure: failure, role: as),
      (session) => AuthState(session: session, role: session.role),
    );
  }

  Future<void> signOut() async {
    await ref.read(signOutUseCaseProvider)();
    state = AuthState(role: state.role);
  }

  /// Called when any request reports the token is no longer valid.
  Future<void> onSessionExpired() async {
    await ref.read(signOutUseCaseProvider)();
    state = AuthState(failure: const SessionExpiredFailure(), role: state.role);
  }
}
