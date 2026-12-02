// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vehicle_position_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VehiclePositionModel {

 String get vehicleId; double get lat; double get lng; double get headingDeg; double get speedKmh; DateTime get recordedAt; int? get batteryPercent;
/// Create a copy of VehiclePositionModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VehiclePositionModelCopyWith<VehiclePositionModel> get copyWith => _$VehiclePositionModelCopyWithImpl<VehiclePositionModel>(this as VehiclePositionModel, _$identity);

  /// Serializes this VehiclePositionModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VehiclePositionModel&&(identical(other.vehicleId, vehicleId) || other.vehicleId == vehicleId)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.headingDeg, headingDeg) || other.headingDeg == headingDeg)&&(identical(other.speedKmh, speedKmh) || other.speedKmh == speedKmh)&&(identical(other.recordedAt, recordedAt) || other.recordedAt == recordedAt)&&(identical(other.batteryPercent, batteryPercent) || other.batteryPercent == batteryPercent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,vehicleId,lat,lng,headingDeg,speedKmh,recordedAt,batteryPercent);

@override
String toString() {
  return 'VehiclePositionModel(vehicleId: $vehicleId, lat: $lat, lng: $lng, headingDeg: $headingDeg, speedKmh: $speedKmh, recordedAt: $recordedAt, batteryPercent: $batteryPercent)';
}


}

/// @nodoc
abstract mixin class $VehiclePositionModelCopyWith<$Res>  {
  factory $VehiclePositionModelCopyWith(VehiclePositionModel value, $Res Function(VehiclePositionModel) _then) = _$VehiclePositionModelCopyWithImpl;
@useResult
$Res call({
 String vehicleId, double lat, double lng, double headingDeg, double speedKmh, DateTime recordedAt, int? batteryPercent
});




}
/// @nodoc
class _$VehiclePositionModelCopyWithImpl<$Res>
    implements $VehiclePositionModelCopyWith<$Res> {
  _$VehiclePositionModelCopyWithImpl(this._self, this._then);

  final VehiclePositionModel _self;
  final $Res Function(VehiclePositionModel) _then;

/// Create a copy of VehiclePositionModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? vehicleId = null,Object? lat = null,Object? lng = null,Object? headingDeg = null,Object? speedKmh = null,Object? recordedAt = null,Object? batteryPercent = freezed,}) {
  return _then(_self.copyWith(
vehicleId: null == vehicleId ? _self.vehicleId : vehicleId // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,headingDeg: null == headingDeg ? _self.headingDeg : headingDeg // ignore: cast_nullable_to_non_nullable
as double,speedKmh: null == speedKmh ? _self.speedKmh : speedKmh // ignore: cast_nullable_to_non_nullable
as double,recordedAt: null == recordedAt ? _self.recordedAt : recordedAt // ignore: cast_nullable_to_non_nullable
as DateTime,batteryPercent: freezed == batteryPercent ? _self.batteryPercent : batteryPercent // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [VehiclePositionModel].
extension VehiclePositionModelPatterns on VehiclePositionModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VehiclePositionModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VehiclePositionModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VehiclePositionModel value)  $default,){
final _that = this;
switch (_that) {
case _VehiclePositionModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VehiclePositionModel value)?  $default,){
final _that = this;
switch (_that) {
case _VehiclePositionModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String vehicleId,  double lat,  double lng,  double headingDeg,  double speedKmh,  DateTime recordedAt,  int? batteryPercent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VehiclePositionModel() when $default != null:
return $default(_that.vehicleId,_that.lat,_that.lng,_that.headingDeg,_that.speedKmh,_that.recordedAt,_that.batteryPercent);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String vehicleId,  double lat,  double lng,  double headingDeg,  double speedKmh,  DateTime recordedAt,  int? batteryPercent)  $default,) {final _that = this;
switch (_that) {
case _VehiclePositionModel():
return $default(_that.vehicleId,_that.lat,_that.lng,_that.headingDeg,_that.speedKmh,_that.recordedAt,_that.batteryPercent);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String vehicleId,  double lat,  double lng,  double headingDeg,  double speedKmh,  DateTime recordedAt,  int? batteryPercent)?  $default,) {final _that = this;
switch (_that) {
case _VehiclePositionModel() when $default != null:
return $default(_that.vehicleId,_that.lat,_that.lng,_that.headingDeg,_that.speedKmh,_that.recordedAt,_that.batteryPercent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VehiclePositionModel extends VehiclePositionModel {
  const _VehiclePositionModel({required this.vehicleId, required this.lat, required this.lng, required this.headingDeg, required this.speedKmh, required this.recordedAt, this.batteryPercent}): super._();
  factory _VehiclePositionModel.fromJson(Map<String, dynamic> json) => _$VehiclePositionModelFromJson(json);

@override final  String vehicleId;
@override final  double lat;
@override final  double lng;
@override final  double headingDeg;
@override final  double speedKmh;
@override final  DateTime recordedAt;
@override final  int? batteryPercent;

/// Create a copy of VehiclePositionModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VehiclePositionModelCopyWith<_VehiclePositionModel> get copyWith => __$VehiclePositionModelCopyWithImpl<_VehiclePositionModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VehiclePositionModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VehiclePositionModel&&(identical(other.vehicleId, vehicleId) || other.vehicleId == vehicleId)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.headingDeg, headingDeg) || other.headingDeg == headingDeg)&&(identical(other.speedKmh, speedKmh) || other.speedKmh == speedKmh)&&(identical(other.recordedAt, recordedAt) || other.recordedAt == recordedAt)&&(identical(other.batteryPercent, batteryPercent) || other.batteryPercent == batteryPercent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,vehicleId,lat,lng,headingDeg,speedKmh,recordedAt,batteryPercent);

@override
String toString() {
  return 'VehiclePositionModel(vehicleId: $vehicleId, lat: $lat, lng: $lng, headingDeg: $headingDeg, speedKmh: $speedKmh, recordedAt: $recordedAt, batteryPercent: $batteryPercent)';
}


}

/// @nodoc
abstract mixin class _$VehiclePositionModelCopyWith<$Res> implements $VehiclePositionModelCopyWith<$Res> {
  factory _$VehiclePositionModelCopyWith(_VehiclePositionModel value, $Res Function(_VehiclePositionModel) _then) = __$VehiclePositionModelCopyWithImpl;
@override @useResult
$Res call({
 String vehicleId, double lat, double lng, double headingDeg, double speedKmh, DateTime recordedAt, int? batteryPercent
});




}
/// @nodoc
class __$VehiclePositionModelCopyWithImpl<$Res>
    implements _$VehiclePositionModelCopyWith<$Res> {
  __$VehiclePositionModelCopyWithImpl(this._self, this._then);

  final _VehiclePositionModel _self;
  final $Res Function(_VehiclePositionModel) _then;

/// Create a copy of VehiclePositionModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? vehicleId = null,Object? lat = null,Object? lng = null,Object? headingDeg = null,Object? speedKmh = null,Object? recordedAt = null,Object? batteryPercent = freezed,}) {
  return _then(_VehiclePositionModel(
vehicleId: null == vehicleId ? _self.vehicleId : vehicleId // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,headingDeg: null == headingDeg ? _self.headingDeg : headingDeg // ignore: cast_nullable_to_non_nullable
as double,speedKmh: null == speedKmh ? _self.speedKmh : speedKmh // ignore: cast_nullable_to_non_nullable
as double,recordedAt: null == recordedAt ? _self.recordedAt : recordedAt // ignore: cast_nullable_to_non_nullable
as DateTime,batteryPercent: freezed == batteryPercent ? _self.batteryPercent : batteryPercent // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
