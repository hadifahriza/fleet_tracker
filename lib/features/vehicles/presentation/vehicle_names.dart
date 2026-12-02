import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/entities/vehicle.dart';
import '../vehicles_providers.dart';

part 'vehicle_names.g.dart';

/// Vehicle id -> display name, for screens that only hold ids (such as the
/// geofence log). Empty while the registry loads or if it fails; callers fall
/// back to the id.
@riverpod
Map<String, String> vehicleNames(Ref ref) => {
  for (final v in ref.watch(vehicleListProvider).value ?? const <Vehicle>[])
    v.id: v.name,
};
