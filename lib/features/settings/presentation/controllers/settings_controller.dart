import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/app_settings.dart';
import '../../settings_providers.dart';

part 'settings_controller.g.dart';

/// Current settings. Synchronous because they are loaded before `runApp`;
/// widgets and the simulator provider can read them without a loading state.
@Riverpod(keepAlive: true)
class SettingsController extends _$SettingsController {
  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  /// Applies [next] immediately (optimistic) and rolls back if saving fails.
  /// Returns the failure, if any, for the UI to show.
  Future<Failure?> update(AppSettings next) async {
    final previous = state;
    state = next;
    final result = await ref.read(updateSettingsUseCaseProvider)(next);
    return result.fold((failure) {
      state = previous;
      return failure;
    }, (_) => null);
  }
}
