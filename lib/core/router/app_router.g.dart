// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// go_router configuration. The auth guard lives in [GoRouter.redirect], so
/// no screen behind login can be reached (or start a tracking connection)
/// without a session.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// go_router configuration. The auth guard lives in [GoRouter.redirect], so
/// no screen behind login can be reached (or start a tracking connection)
/// without a session.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// go_router configuration. The auth guard lives in [GoRouter.redirect], so
  /// no screen behind login can be reached (or start a tracking connection)
  /// without a session.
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

String _$appRouterHash() => r'c060fddbf7dfeb7d2d3e6f6f59c564ad53a60cee';
