/// This device is reporting as [vehicleId] since [startedAt] (driver mode).
///
/// Persisted, so a shift survives an app restart: a driver who reboots the
/// phone halfway through the day should not have to start again.
class DriverShift {
  const DriverShift({required this.vehicleId, required this.startedAt});

  final String vehicleId;
  final DateTime startedAt;

  @override
  bool operator ==(Object other) =>
      other is DriverShift &&
      other.vehicleId == vehicleId &&
      other.startedAt == startedAt;

  @override
  int get hashCode => Object.hash(vehicleId, startedAt);
}
