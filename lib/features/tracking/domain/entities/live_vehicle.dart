import '../../../vehicles/domain/entities/vehicle.dart';
import 'vehicle_position.dart';

/// What the live map renders: a registry entry, its latest sample and the
/// status derived from both.
class LiveVehicle {
  const LiveVehicle({
    required this.vehicle,
    required this.position,
    required this.status,
  });

  final Vehicle vehicle;
  final VehiclePosition position;
  final VehicleStatus status;

  String get id => vehicle.id;
}
