import '../../../../core/error/failures.dart';
import '../../../driver/data/datasources/position_upload_remote_data_source.dart';
import '../../../driver/data/datasources/stops_remote_data_source.dart';
import '../../../driver/data/models/stop_model.dart';
import '../../../routes_history/data/datasources/route_history_remote_data_source.dart';
import '../../../vehicles/data/datasources/vehicle_remote_data_source.dart';
import '../../../vehicles/data/models/vehicle_model.dart';
import '../models/vehicle_position_model.dart';
import 'tracking_remote_data_source.dart';

/// Stand-in used when the simulator is off and no backend URL is set.
/// Fails with a specific failure so the UI can offer the right fix
/// ("turn on simulator") instead of a generic network error.
class NotConfiguredDataSource
    implements
        TrackingRemoteDataSource,
        VehicleRemoteDataSource,
        RouteHistoryRemoteDataSource,
        PositionUploadRemoteDataSource,
        StopsRemoteDataSource {
  const NotConfiguredDataSource();

  @override
  Stream<List<VehiclePositionModel>> watchPositions() =>
      Stream.error(const RealtimeNotConfiguredFailure());

  @override
  Future<List<VehicleModel>> fetchVehicles() =>
      Future.error(const RealtimeNotConfiguredFailure());

  @override
  Future<List<VehiclePositionModel>> fetchRoute(
    String vehicleId,
    DateTime from,
    DateTime to,
  ) => Future.error(const RealtimeNotConfiguredFailure());

  @override
  Future<void> uploadPositions(
    String vehicleId,
    List<VehiclePositionModel> positions,
  ) => Future.error(const RealtimeNotConfiguredFailure());

  @override
  Future<List<StopModel>> fetchStops(String vehicleId, DateTime day) =>
      Future.error(const RealtimeNotConfiguredFailure());

  @override
  Future<List<StopModel>> saveStops(
    String vehicleId,
    DateTime day,
    List<StopDraftModel> stops,
  ) => Future.error(const RealtimeNotConfiguredFailure());
}
