import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_spacing.dart';
import '../utils/geo.dart';
import 'base_map.dart';

/// Picks a named place: move the map under the pin, type a name, save.
///
/// [onSave] returns an error message to show under the name, or null when
/// the place was taken; the page then closes. Used by the driver's own
/// stops and by the admin's stop assignment.
class PlacePickerPage extends StatefulWidget {
  const PlacePickerPage({required this.start, required this.onSave, super.key});

  final GeoPoint start;
  final Future<String?> Function(String name, GeoPoint point) onSave;

  @override
  State<PlacePickerPage> createState() => _PlacePickerPageState();
}

class _PlacePickerPageState extends State<PlacePickerPage> {
  final _map = MapController();
  final _name = TextEditingController();
  String? _error;
  bool _saving = false;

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
      return widget.start; // map not laid out yet
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final error = await widget.onSave(_name.text, _center());
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _saving = false;
        _error = error;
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
                  initialCenter: widget.start,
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
