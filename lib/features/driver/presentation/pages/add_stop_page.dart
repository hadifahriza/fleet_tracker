import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/geo.dart';
import '../../../../core/widgets/base_map.dart';
import '../../../../l10n/app_localizations.dart';
import '../controllers/driver_itinerary_controller.dart';
import '../controllers/driver_mode_controller.dart';

/// Adds a stop of the driver's own: move the map under the pin, name it,
/// save. Starts at the driver's position.
class AddStopPage extends ConsumerStatefulWidget {
  const AddStopPage({super.key});

  @override
  ConsumerState<AddStopPage> createState() => _AddStopPageState();
}

class _AddStopPageState extends ConsumerState<AddStopPage> {
  final _map = MapController();
  final _name = TextEditingController();
  late final GeoPoint _start;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final itinerary = ref.read(driverItineraryProvider);
    _start =
        ref.read(driverModeProvider).position ??
        itinerary.next?.point ??
        const GeoPoint(-6.2, 106.83);
  }

  @override
  void dispose() {
    _map.dispose();
    _name.dispose();
    super.dispose();
  }

  GeoPoint _center() {
    try {
      final c = _map.camera.center;
      return GeoPoint(c.latitude, c.longitude);
    } on Object {
      return _start; // map not laid out yet
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    final failure = await ref
        .read(driverItineraryProvider.notifier)
        .addStop(_name.text, _center());
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _saving = false;
        _error = failure.message(l10n);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.addStopTitle)),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                BaseMap(
                  controller: _map,
                  initialCenter: _start,
                  initialZoom: 16,
                  children: const [],
                ),
                // The pin's tip marks the map's centre.
                IgnorePointer(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 40),
                    child: Icon(
                      Icons.location_on_rounded,
                      size: 44,
                      color: theme.colorScheme.tertiary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.addStopHint, style: theme.textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.s),
                  TextField(
                    key: const Key('stop-name'),
                    controller: _name,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _save(),
                    decoration: InputDecoration(
                      labelText: l10n.stopNameLabel,
                      errorText: _error,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  FilledButton(
                    key: const Key('stop-save'),
                    onPressed: _saving ? null : _save,
                    child: Text(l10n.save),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
