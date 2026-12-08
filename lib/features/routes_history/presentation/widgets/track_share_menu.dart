import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/share_anchor.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../vehicles/presentation/vehicle_names.dart';
import '../../domain/entities/track_export.dart';
import '../controllers/route_history_controller.dart';
import '../controllers/track_sharing_controller.dart';

enum _Action { gpx, geoJson, link }

/// Export the route on screen as GPX or GeoJSON, or (with a fleet server)
/// make a time-limited link to it. Enabled once a route with points has
/// loaded.
class TrackShareMenu extends ConsumerWidget {
  const TrackShareMenu({super.key});

  /// Where the share sheet should point on iPad: this button.
  static ShareAnchor? _anchor(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final origin = box.localToGlobal(Offset.zero);
    return (
      left: origin.dx,
      top: origin.dy,
      width: box.size.width,
      height: box.size.height,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final route = ref.watch(currentRouteProvider);
    final busy = ref.watch(trackSharingProvider);
    final canLink = ref.watch(canCreateShareLinksProvider);
    final ready =
        !route.isLoading && !route.hasError && route.value?.isEmpty == false;

    if (busy) {
      return const SizedBox.square(
        dimension: 48,
        child: Padding(
          padding: EdgeInsets.all(14),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    void showFailure(Failure failure) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failure.message(l10n))));

    Future<void> onSelected(_Action action) async {
      final controller = ref.read(trackSharingProvider.notifier);
      final anchor = _anchor(context);
      switch (action) {
        case _Action.gpx || _Action.geoJson:
          final failure = await controller.export(
            action == _Action.gpx ? TrackFormat.gpx : TrackFormat.geoJson,
            anchor: anchor,
          );
          if (failure != null && context.mounted) showFailure(failure);
        case _Action.link:
          final validity = await showDialog<ShareLinkValidity>(
            context: context,
            builder: (_) => const _ValidityDialog(),
          );
          if (validity == null || !context.mounted) return;
          final result = await controller.createLink(validity);
          if (!context.mounted) return;
          switch (result) {
            case Left(:final value):
              showFailure(value);
            case Right(:final value):
              await showDialog<void>(
                context: context,
                builder: (_) => _LinkDialog(link: value, anchor: anchor),
              );
          }
      }
    }

    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          key: const Key('export-gpx'),
          leadingIcon: const Icon(Icons.route_outlined),
          onPressed: () => onSelected(_Action.gpx),
          child: Text(l10n.exportGpx),
        ),
        MenuItemButton(
          key: const Key('export-geojson'),
          leadingIcon: const Icon(Icons.data_object_rounded),
          onPressed: () => onSelected(_Action.geoJson),
          child: Text(l10n.exportGeoJson),
        ),
        if (canLink)
          MenuItemButton(
            key: const Key('create-share-link'),
            leadingIcon: const Icon(Icons.link_rounded),
            onPressed: () => onSelected(_Action.link),
            child: Text(l10n.createShareLink),
          ),
      ],
      builder: (context, menu, _) => IconButton.filledTonal(
        key: const Key('track-share-menu'),
        tooltip: l10n.trackShareMenu,
        onPressed: ready
            ? () => menu.isOpen ? menu.close() : menu.open()
            : null,
        icon: const Icon(Icons.ios_share_rounded),
      ),
    );
  }
}

class _ValidityDialog extends StatelessWidget {
  const _ValidityDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SimpleDialog(
      title: Text(l10n.shareLinkValidityTitle),
      children: [
        for (final (validity, label) in [
          (ShareLinkValidity.oneHour, l10n.shareLinkOneHour),
          (ShareLinkValidity.oneDay, l10n.shareLinkOneDay),
          (ShareLinkValidity.sevenDays, l10n.shareLinkSevenDays),
        ])
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(validity),
            child: Text(label),
          ),
      ],
    );
  }
}

/// Shows the new link with its expiry, to copy or share.
class _LinkDialog extends ConsumerWidget {
  const _LinkDialog({required this.link, required this.anchor});

  final ShareLink link;
  final ShareAnchor? anchor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final until = DateFormat.yMMMd(
      locale,
    ).add_Hm().format(link.expiresAt.toLocal());
    final id = ref.read(historySelectionControllerProvider).vehicleId ?? '';
    final vehicle = ref.read(vehicleNamesProvider)[id] ?? id;
    final url = link.url.toString();

    return AlertDialog(
      title: Text(l10n.shareLinkReadyTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(url, key: const Key('share-link-url')),
          const SizedBox(height: 12),
          Text(l10n.shareLinkExpires(until)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
        TextButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: url));
            if (!context.mounted) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.linkCopied)));
          },
          child: Text(l10n.copyLink),
        ),
        FilledButton(
          onPressed: () async {
            final failure = await ref
                .read(trackSharingProvider.notifier)
                .shareMessage(
                  l10n.shareLinkMessage(vehicle, url, until),
                  anchor: anchor,
                );
            if (failure != null && context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(failure.message(l10n))));
            }
          },
          child: Text(l10n.share),
        ),
      ],
    );
  }
}
