import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/geo.dart';
import '../../domain/entities/location_access.dart';
import '../../tracking_providers.dart';

part 'device_location_controller.g.dart';

/// Current permission state, for the Settings tile.
@riverpod
Future<LocationAccess> locationAccess(Ref ref) =>
    ref.watch(checkLocationAccessUseCaseProvider)();

/// This device's last located position (the blue dot), null until located.
@riverpod
class DeviceLocationController extends _$DeviceLocationController {
  @override
  GeoPoint? build() => null;

  /// True when the app must show its rationale before the OS prompt.
  Future<bool> needsRationale() async {
    final access = await ref.read(checkLocationAccessUseCaseProvider)();
    return access == LocationAccess.notDetermined ||
        access == LocationAccess.denied;
  }

  Future<LocationAccess> requestAccess() async {
    final access = await ref.read(requestLocationAccessUseCaseProvider)();
    ref.invalidate(locationAccessProvider);
    return access;
  }

  Future<Either<Failure, GeoPoint>> locate() async {
    final result = await ref.read(getDeviceLocationUseCaseProvider)();
    result.map((point) => state = point);
    return result;
  }

  Future<void> openSettingsFor(Failure failure) async {
    await ref.read(openLocationSettingsUseCaseProvider)(failure);
    ref.invalidate(locationAccessProvider);
  }
}
