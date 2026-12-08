import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/geo.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../reports/presentation/report_formatters.dart';
import '../controllers/driver_itinerary_controller.dart';
import '../controllers/driver_mode_controller.dart';
import '../pages/add_stop_page.dart';
import 'itinerary_map.dart';

/// "-6.175392, 106.827153": the same in every language, so it can be read
/// out or typed into another app.
String formatCoordinates(GeoPoint p) =>
    '${p.latitude.toStringAsFixed(6)}, ${p.longitude.toStringAsFixed(6)}';

/// The next destination: where it is, how far by road, and "Arrived".
class NextDestinationCard extends ConsumerWidget {
  const NextDestinationCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final itinerary = ref.watch(driverItineraryProvider);
    final hasFix =
        ref.watch(driverModeProvider.select((d) => d.position)) != null;
    final next = itinerary.next;

    if (itinerary.loading) return const SizedBox.shrink();
    if (next == null) {
      return ListTile(
        leading: Icon(
          itinerary.stops.isEmpty
              ? Icons.add_location_alt_outlined
              : Icons.flag_rounded,
        ),
        title: Text(
          itinerary.stops.isEmpty
              ? l10n.driverNoDestinations
              : l10n.driverAllDone,
        ),
      );
    }

    final route = itinerary.route;
    final String routeText;
    if (route != null) {
      final distance = formatKm(l10n, locale, route.distanceMeters / 1000);
      final duration = formatDuration(l10n, route.duration);
      routeText = route.followsRoads
          ? l10n.driverRouteRoad(distance, duration)
          : l10n.driverRouteStraight(distance, duration);
    } else {
      routeText = itinerary.routing || hasFix
          ? l10n.driverPlanning
          : l10n.driverWaitingForGps;
    }

    return Card(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.s,
        AppSpacing.m,
        AppSpacing.s,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.driverNext(next.name),
              key: const Key('driver-next'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            SelectableText(
              formatCoordinates(next.point),
              style: theme.textTheme.bodySmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            Row(
              children: [
                Icon(
                  route?.followsRoads == false
                      ? Icons.straight_rounded
                      : Icons.directions_rounded,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    routeText,
                    key: const Key('driver-route'),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Wrap(
              spacing: AppSpacing.s,
              children: [
                FilledButton.tonalIcon(
                  key: const Key('driver-arrived'),
                  onPressed: () =>
                      ref.read(driverItineraryProvider.notifier).arrive(next),
                  icon: const Icon(Icons.check_rounded),
                  label: Text(l10n.driverArrived),
                ),
                TextButton.icon(
                  onPressed: hasFix && !itinerary.routing
                      ? () =>
                            ref.read(driverItineraryProvider.notifier).reroute()
                      : null,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(l10n.driverReroute),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Every destination of the shift, in visiting order, with coordinates.
class DestinationList extends ConsumerWidget {
  const DestinationList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final itinerary = ref.watch(driverItineraryProvider);
    final stops = itinerary.stops;
    final next = itinerary.next;
    final done = stops.where((s) => s.isDone).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (itinerary.refreshFailure case final failure?)
          ListTile(
            leading: Icon(
              Icons.cloud_off_outlined,
              color: theme.colorScheme.error,
            ),
            title: Text(l10n.driverStopsOffline),
            subtitle: Text(failure.message(l10n)),
            trailing: TextButton(
              onPressed: () =>
                  ref.read(driverItineraryProvider.notifier).refresh(),
              child: Text(l10n.tryAgain),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.m,
            AppSpacing.m,
            AppSpacing.s,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  stops.isEmpty
                      ? l10n.driverDestinations
                      : '${l10n.driverDestinations} · '
                            '${l10n.driverDestinationsDone(done, stops.length)}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              TextButton.icon(
                key: const Key('driver-add-stop'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    fullscreenDialog: true,
                    builder: (_) => const AddStopPage(),
                  ),
                ),
                icon: const Icon(Icons.add_location_alt_outlined),
                label: Text(l10n.driverAddStop),
              ),
            ],
          ),
        ),
        for (final (i, stop) in stops.indexed)
          ListTile(
            key: Key('stop-${stop.id}'),
            leading: DestinationBadge(
              number: i + 1,
              stop: stop,
              isNext: stop.id == next?.id,
              size: 36,
            ),
            title: Text(
              stop.name,
              style: stop.isDone
                  ? TextStyle(color: theme.colorScheme.onSurfaceVariant)
                  : null,
            ),
            subtitle: Text(
              [
                formatCoordinates(stop.point),
                if (stop.arrivedAt case final at?)
                  l10n.driverArrivedAt(DateFormat.Hm(locale).format(at)),
                if (stop.isOwn) l10n.driverOwnStop,
              ].join('\n'),
            ),
            isThreeLine: stop.isDone || stop.isOwn,
            trailing: stop.isOwn
                ? IconButton(
                    tooltip: l10n.driverRemoveStop,
                    onPressed: () => ref
                        .read(driverItineraryProvider.notifier)
                        .removeStop(stop),
                    icon: const Icon(Icons.delete_outline_rounded),
                  )
                : null,
          ),
      ],
    );
  }
}
