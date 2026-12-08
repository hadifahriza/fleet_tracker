import '../../../tracking/domain/entities/vehicle_position.dart';

/// A sample waiting in the offline queue. [id] grows with insertion order,
/// so the oldest samples are sent first and the server receives each
/// vehicle's track in time order.
class QueuedPosition {
  const QueuedPosition({required this.id, required this.position});

  final int id;
  final VehiclePosition position;
}
