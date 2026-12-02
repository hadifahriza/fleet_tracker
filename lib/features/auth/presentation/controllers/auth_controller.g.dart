// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the signed-in state. The router listens to [AuthState.isSignedIn]
/// to move between login and the app.

@ProviderFor(AuthController)
final authControllerProvider = AuthControllerProvider._();

/// Owns the signed-in state. The router listens to [AuthState.isSignedIn]
/// to move between login and the app.
final class AuthControllerProvider
    extends $NotifierProvider<AuthController, AuthState> {
  /// Owns the signed-in state. The router listens to [AuthState.isSignedIn]
  /// to move between login and the app.
  AuthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authControllerHash();

  @$internal
  @override
  AuthController create() => AuthController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthState>(value),
    );
  }
}

String _$authControllerHash() => r'd4ccd2ddd1fdf10fd4c1315cb0bd4b34d5e916d5';

/// Owns the signed-in state. The router listens to [AuthState.isSignedIn]
/// to move between login and the app.

abstract class _$AuthController extends $Notifier<AuthState> {
  AuthState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AuthState, AuthState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AuthState, AuthState>,
              AuthState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
