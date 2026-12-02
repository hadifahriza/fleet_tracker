import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/geo.dart';
import '../../domain/entities/vehicle_position.dart';

part 'vehicle_position_model.freezed.dart';
part 'vehicle_position_model.g.dart';

/// Wire format of a position sample (REST history and WebSocket stream):
///
/// ```json
/// {"vehicle_id":"V001","lat":-6.2,"lng":106.8,"heading_deg":90,
///  "speed_kmh":42.5,"battery_percent":87,"recorded_at":"2026-01-01T08:00:00Z"}
/// ```
@freezed
abstract class VehiclePositionModel with _$VehiclePositionModel {
  const factory VehiclePositionModel({
    required String vehicleId,
    required double lat,
    required double lng,
    required double headingDeg,
    required double speedKmh,
    required DateTime recordedAt,
    int? batteryPercent,
  }) = _VehiclePositionModel;

  const VehiclePositionModel._();

  factory VehiclePositionModel.fromJson(Map<String, dynamic> json) =>
      _$VehiclePositionModelFromJson(json);

  factory VehiclePositionModel.fromEntity(VehiclePosition p) =>
      VehiclePositionModel(
        vehicleId: p.vehicleId,
        lat: p.point.latitude,
        lng: p.point.longitude,
        headingDeg: p.headingDeg,
        speedKmh: p.speedKmh,
        recordedAt: p.recordedAt,
        batteryPercent: p.batteryPercent,
      );

  VehiclePosition toEntity() => VehiclePosition(
    vehicleId: vehicleId,
    point: GeoPoint(lat, lng),
    headingDeg: headingDeg,
    speedKmh: speedKmh,
    recordedAt: recordedAt.toLocal(),
    batteryPercent: batteryPercent,
  );
}
