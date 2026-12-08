// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// go_router configuration. The guard lives in [GoRouter.redirect] and
/// follows [appGateProvider]: no screen behind the sign in can be reached
/// (or start a tracking connection) without a session, admins only reach
/// the admin screens, and drivers only the driver ones.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// go_router configuration. The guard lives in [GoRouter.redirect] and
/// follows [appGateProvider]: no screen behind the sign in can be reached
/// (or start a tracking connection) without a session, admins only reach
/// the admin screens, and drivers only the driver ones.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// go_router configuration. The guard lives in [GoRouter.redirect] and
  /// follows [appGateProvider]: no screen behind the sign in can be reached
  /// (or start a tracking connection) without a session, admins only reach
  /// the admin screens, and drivers only the driver ones.
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'40fda80d33c4dd623eb29f4170f18f4a06c4ef23';
