// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'track_sharing_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether this build can make share links (a fleet server, simulator off).

@ProviderFor(canCreateShareLinks)
final canCreateShareLinksProvider = CanCreateShareLinksProvider._();

/// Whether this build can make share links (a fleet server, simulator off).

final class CanCreateShareLinksProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether this build can make share links (a fleet server, simulator off).
  CanCreateShareLinksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'canCreateShareLinksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$canCreateShareLinksHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return canCreateShareLinks(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$canCreateShareLinksHash() =>
    r'9a036b2c983f30f720d0d0a2a55151d62dae06c4';

/// Exports and share links for the route on the history screen. The state
/// is true while one is in progress, so the menu cannot start a second.

@ProviderFor(TrackSharing)
final trackSharingProvider = TrackSharingProvider._();

/// Exports and share links for the route on the history screen. The state
/// is true while one is in progress, so the menu cannot start a second.
final class TrackSharingProvider extends $NotifierProvider<TrackSharing, bool> {
  /// Exports and share links for the route on the history screen. The state
  /// is true while one is in progress, so the menu cannot start a second.
  TrackSharingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trackSharingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trackSharingHash();

  @$internal
  @override
  TrackSharing create() => TrackSharing();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$trackSharingHash() => r'f02cd55d9469af5b9021695a637cfa2f5195e171';

/// Exports and share links for the route on the history screen. The state
/// is true while one is in progress, so the menu cannot start a second.

abstract class _$TrackSharing extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
