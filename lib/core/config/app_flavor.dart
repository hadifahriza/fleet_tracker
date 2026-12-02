/// The build environment the app was compiled for.
///
/// The value comes from Flutter's `--flavor` (or `default-flavor` in
/// `pubspec.yaml`), which also selects the Android product flavor and the
/// iOS scheme. Environment-specific *values* (URLs, simulator defaults) live
/// in `env/<flavor>.env`, so this enum only answers "which environment is
/// this?", e.g. to show a banner outside production.
enum AppFlavor {
  dev,
  staging,
  prod;

  /// Maps a flavor name to a value. Unknown or missing names fall back to
  /// [dev], so a misconfigured build shows the non-production banner instead
  /// of passing for production.
  static AppFlavor parse(String? name) => switch (name?.trim().toLowerCase()) {
    'prod' || 'production' => prod,
    'staging' || 'stg' => staging,
    _ => dev,
  };

  bool get isProduction => this == prod;

  /// Short label for the corner banner ("DEV", "STAGING").
  String get label => name.toUpperCase();
}
