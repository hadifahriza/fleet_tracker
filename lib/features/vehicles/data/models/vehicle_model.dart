import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/vehicle.dart';

part 'vehicle_model.freezed.dart';
part 'vehicle_model.g.dart';

/// `{"id":"V001","name":"Truck 01","plate_number":"B 1234 XYZ"}`
@freezed
abstract class VehicleModel with _$VehicleModel {
  const factory VehicleModel({
    required String id,
    required String name,
    required String plateNumber,
  }) = _VehicleModel;

  const VehicleModel._();

  factory VehicleModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleModelFromJson(json);

  Vehicle toEntity() => Vehicle(id: id, name: name, plateNumber: plateNumber);
}
