// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle_position_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VehiclePositionModel _$VehiclePositionModelFromJson(
  Map<String, dynamic> json,
) => _VehiclePositionModel(
  vehicleId: json['vehicle_id'] as String,
  lat: (json['lat'] as num).toDouble(),
  lng: (json['lng'] as num).toDouble(),
  headingDeg: (json['heading_deg'] as num).toDouble(),
  speedKmh: (json['speed_kmh'] as num).toDouble(),
  recordedAt: DateTime.parse(json['recorded_at'] as String),
  batteryPercent: (json['battery_percent'] as num?)?.toInt(),
);

Map<String, dynamic> _$VehiclePositionModelToJson(
  _VehiclePositionModel instance,
) => <String, dynamic>{
  'vehicle_id': instance.vehicleId,
  'lat': instance.lat,
  'lng': instance.lng,
  'heading_deg': instance.headingDeg,
  'speed_kmh': instance.speedKmh,
  'recorded_at': instance.recordedAt.toIso8601String(),
  'battery_percent': instance.batteryPercent,
};
