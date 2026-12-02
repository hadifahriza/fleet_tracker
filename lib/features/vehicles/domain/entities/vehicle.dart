/// A vehicle in the fleet registry. Only the identity that rarely changes;
/// live telemetry lives in `VehiclePosition`.
class Vehicle {
  const Vehicle({
    required this.id,
    required this.name,
    required this.plateNumber,
  });

  final String id;
  final String name;
  final String plateNumber;

  @override
  bool operator ==(Object other) =>
      other is Vehicle &&
      other.id == id &&
      other.name == name &&
      other.plateNumber == plateNumber;

  @override
  int get hashCode => Object.hash(id, name, plateNumber);
}

/// Operational state shown on the map. Derived from telemetry, never sent by
/// the server, so every client applies the same rule
/// (see `ResolveVehicleStatus`).
enum VehicleStatus { moving, idle, offline }
