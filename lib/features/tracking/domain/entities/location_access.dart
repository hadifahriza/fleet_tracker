/// Where the app stands with device location, collapsed from the platform's
/// permission enums into the cases the UI actually handles differently.
enum LocationAccess {
  /// Permission granted and GPS is on.
  granted,

  /// Never asked. The UI must explain why before asking.
  notDetermined,

  /// Refused once; asking again is allowed.
  denied,

  /// Refused permanently; only system settings can change it.
  deniedForever,

  /// Permission may be fine, but GPS is switched off.
  serviceDisabled,
}
