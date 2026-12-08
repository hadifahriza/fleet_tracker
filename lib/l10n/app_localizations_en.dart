// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Fleet Tracker';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'See every vehicle in your fleet, live.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signInButton => 'Sign in';

  @override
  String demoAccountHint(String email, String password) {
    return 'Demo account: $email / $password';
  }

  @override
  String get useDemoAccount => 'Use demo account';

  @override
  String get navMap => 'Map';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get statusMoving => 'Moving';

  @override
  String get statusIdle => 'Idle';

  @override
  String get statusOffline => 'Offline';

  @override
  String statusCount(int count, String status) {
    return '$count $status';
  }

  @override
  String vehicleMarkerLabel(String name, String status) {
    return '$name, $status';
  }

  @override
  String get mapConnecting => 'Connecting to your fleet…';

  @override
  String get mapReconnecting => 'Connection lost. Reconnecting…';

  @override
  String get mapEmptyTitle => 'No vehicles reporting';

  @override
  String get mapEmptyBody =>
      'Vehicles appear on the map as soon as they send their first position.';

  @override
  String get myLocation => 'Show my location';

  @override
  String get turnOnSimulator => 'Turn on simulator';

  @override
  String get tryAgain => 'Try again';

  @override
  String get openSettings => 'Open settings';

  @override
  String get turnOnLocation => 'Turn on location';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get locationRationaleTitle => 'Use your location?';

  @override
  String get locationRationaleBody =>
      'Fleet Tracker uses this device\'s location only to centre the map on where you are. It is not sent to the server and is never read in the background.';

  @override
  String get notNow => 'Not now';

  @override
  String get continueLabel => 'Continue';

  @override
  String get speedLabel => 'Speed';

  @override
  String get batteryLabel => 'Battery';

  @override
  String get lastSeenLabel => 'Last seen';

  @override
  String speedValue(int speed) {
    return '$speed km/h';
  }

  @override
  String batteryValue(int percent) {
    return '$percent%';
  }

  @override
  String get notReported => 'Not reported';

  @override
  String get lastSeenJustNow => 'Just now';

  @override
  String lastSeenMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String lastSeenHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String get viewRouteHistory => 'View route history';

  @override
  String get historyTitle => 'Route history';

  @override
  String get vehicleLabel => 'Vehicle';

  @override
  String get historyPickTitle => 'Pick a vehicle';

  @override
  String get historyPickBody =>
      'Choose a vehicle and a time range to replay where it went.';

  @override
  String get rangeToday => 'Today';

  @override
  String get rangeLast24h => 'Last 24 h';

  @override
  String get rangePickDate => 'Date';

  @override
  String get historyEmptyTitle => 'No route in this range';

  @override
  String get historyEmptyBody =>
      'This vehicle did not report any position during this period.';

  @override
  String get changeRange => 'Show last 24 h';

  @override
  String get historyLoading => 'Loading route…';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String playbackSpeed(int speed) {
    return 'Playback speed $speed×';
  }

  @override
  String get distanceLabel => 'Distance';

  @override
  String get tripsLabel => 'Trips';

  @override
  String get stopsLabel => 'Stops';

  @override
  String distanceValue(String km) {
    return '$km km';
  }

  @override
  String get replaySlider => 'Replay position';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionDemo => 'Demo';

  @override
  String get simulatorTitle => 'Vehicle simulator';

  @override
  String get simulatorSubtitle =>
      'Show virtual vehicles instead of connecting to the server.';

  @override
  String get simulatedVehiclesTitle => 'Simulated vehicles';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get sectionPrivacy => 'Privacy';

  @override
  String get locationTitle => 'Device location';

  @override
  String get locationAllowed => 'Allowed';

  @override
  String get locationNotAllowed => 'Not allowed — tap to allow';

  @override
  String get locationBlocked => 'Blocked — open system settings';

  @override
  String get locationServiceOff => 'Location is off on this device';

  @override
  String get retentionTitle => 'Location history kept on this device';

  @override
  String retentionValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get sectionAccount => 'Account';

  @override
  String signedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get signOut => 'Sign out';

  @override
  String get errorNetwork => 'Can\'t reach the server. Check your connection.';

  @override
  String get errorServer => 'The server had a problem. Try again in a moment.';

  @override
  String get errorInvalidCredentials => 'Email or password is incorrect.';

  @override
  String get errorSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorCache => 'Couldn\'t read data stored on this device.';

  @override
  String get errorExport => 'Couldn\'t export the report on this device.';

  @override
  String get errorRealtimeNotConfigured =>
      'No live data source. Turn on the simulator, or set WS_URL in the env file.';

  @override
  String get errorLocationServiceDisabled =>
      'Location is turned off on this device.';

  @override
  String get errorLocationPermission =>
      'Location permission is needed to show where you are.';

  @override
  String get errorLocationPermissionPermanent =>
      'Location permission is blocked. Allow it in system settings.';

  @override
  String get errorUnexpected => 'Something went wrong. Please try again.';

  @override
  String get validationEmptyEmail => 'Enter your email.';

  @override
  String get validationInvalidEmail => 'Enter a valid email address.';

  @override
  String get validationEmptyPassword => 'Enter your password.';

  @override
  String get validationInvalidTimeRange =>
      'The end of the range must be after the start.';

  @override
  String get validationTimeRangeTooLong => 'Choose a range of 7 days or less.';

  @override
  String get validationVehicleCountOutOfRange =>
      'Choose between 1 and 500 vehicles.';

  @override
  String get validationEmptyGeofenceName => 'Enter a name for the zone.';

  @override
  String get validationGeofenceRadiusOutOfRange =>
      'Choose a radius between 10 m and 50 km.';

  @override
  String get validationPolygonTooFewVertices =>
      'A zone needs at least 3 points.';

  @override
  String get validationPolygonSelfIntersecting =>
      'The zone\'s edges must not cross each other.';

  @override
  String get validationReportDayInFuture => 'Choose today or an earlier day.';

  @override
  String get navZones => 'Zones';

  @override
  String get zonesTitle => 'Zones';

  @override
  String get zonesTabList => 'Zones';

  @override
  String get zonesTabActivity => 'Today';

  @override
  String get zonesEmptyTitle => 'No zones yet';

  @override
  String get zonesEmptyBody =>
      'Draw a zone to see when vehicles enter or leave it.';

  @override
  String get newZone => 'New zone';

  @override
  String get editZone => 'Edit zone';

  @override
  String zoneCircleSummary(String radius) {
    return 'Circle · $radius';
  }

  @override
  String zonePolygonSummary(int count) {
    return 'Polygon · $count points';
  }

  @override
  String get zoneShapeCircle => 'Circle';

  @override
  String get zoneShapePolygon => 'Polygon';

  @override
  String get zoneNameLabel => 'Zone name';

  @override
  String zoneRadiusLabel(String radius) {
    return 'Radius: $radius';
  }

  @override
  String get zoneCircleHint => 'Tap the map to place the centre.';

  @override
  String zonePolygonHint(int count) {
    return 'Tap the map to add points ($count so far).';
  }

  @override
  String get undoPoint => 'Undo last point';

  @override
  String get clearPoints => 'Clear points';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String deleteZoneTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get deleteZoneBody => 'Its enter and exit history is deleted too.';

  @override
  String get zoneNotFound => 'This zone no longer exists.';

  @override
  String get activityEmptyTitle => 'No activity today';

  @override
  String get activityEmptyBody =>
      'Entries and exits appear here as vehicles cross zone edges.';

  @override
  String geofenceEntered(String vehicle, String zone) {
    return '$vehicle entered $zone';
  }

  @override
  String geofenceExited(String vehicle, String zone) {
    return '$vehicle left $zone';
  }

  @override
  String geofenceMoreEvents(String message, int count) {
    return '$message (+$count more)';
  }

  @override
  String distanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String distanceKilometers(String km) {
    return '$km km';
  }

  @override
  String get dailyReportTitle => 'Daily report';

  @override
  String get reportPreviousDay => 'Previous day';

  @override
  String get reportNextDay => 'Next day';

  @override
  String get reportLoading => 'Building report…';

  @override
  String get reportEmptyTitle => 'No vehicles';

  @override
  String get reportEmptyBody => 'There are no vehicles in the fleet yet.';

  @override
  String get reportFleetTitle => 'Fleet total';

  @override
  String get reportActiveTime => 'Active time';

  @override
  String get reportAvgSpeed => 'Avg speed';

  @override
  String reportReporting(int count, int total) {
    return '$count of $total vehicles reported';
  }

  @override
  String get reportNoData => 'No data for this day';

  @override
  String get reportParked => 'Parked all day';

  @override
  String reportActive(String duration) {
    return '$duration active';
  }

  @override
  String reportTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips',
      one: '1 trip',
    );
    return '$_temp0';
  }

  @override
  String reportStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
    );
    return '$_temp0';
  }

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get trackShareMenu => 'Export or share this route';

  @override
  String get exportGpx => 'Export GPX';

  @override
  String get exportGeoJson => 'Export GeoJSON';

  @override
  String get createShareLink => 'Create share link…';

  @override
  String get shareLinkValidityTitle => 'Link works for';

  @override
  String get shareLinkOneHour => '1 hour';

  @override
  String get shareLinkOneDay => '24 hours';

  @override
  String get shareLinkSevenDays => '7 days';

  @override
  String get shareLinkReadyTitle => 'Share link ready';

  @override
  String shareLinkExpires(String time) {
    return 'Anyone with this link can see this route until $time.';
  }

  @override
  String shareLinkMessage(String vehicle, String url, String time) {
    return '$vehicle route: $url (valid until $time)';
  }

  @override
  String get copyLink => 'Copy';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get share => 'Share';

  @override
  String get close => 'Close';

  @override
  String get validationEmptyTrack =>
      'There is no route to export for this time.';

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHoursMinutes(int hours, String minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get driverNotificationTitle => 'Driver mode is on';

  @override
  String get driverNotificationText =>
      'Sending this vehicle\'s location to the fleet.';

  @override
  String get driverStart => 'Start shift';

  @override
  String get driverEnd => 'End shift';

  @override
  String driverOnShift(String vehicle) {
    return 'On shift as $vehicle';
  }

  @override
  String driverSince(String time) {
    return 'Since $time';
  }

  @override
  String driverQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count locations waiting to upload',
      one: '1 location waiting to upload',
      zero: 'Everything sent',
    );
    return '$_temp0';
  }

  @override
  String driverLastSent(String time) {
    return 'Last sent at $time';
  }

  @override
  String get driverNothingSent => 'Nothing sent yet';

  @override
  String get driverSendNow => 'Send now';

  @override
  String get driverRetrying => 'Will try again automatically.';

  @override
  String get driverForegroundOnly => 'Sending only while the app is open';

  @override
  String get driverForegroundOnlyBody =>
      'Allow location \"All the time\" to keep sending in the background.';

  @override
  String get driverBackgroundTitle => 'Keep sending in the background?';

  @override
  String get driverBackgroundBody =>
      'While you\'re on shift, Fleet Tracker sends this vehicle\'s location even when the app is closed or the screen is off, so the fleet map stays up to date. It stops when you end your shift. On Android, choose \"Allow all the time\" on the next screen.';

  @override
  String get driverOnlyWhileOpen => 'Only while open';

  @override
  String get errorDriverAccount =>
      'This is a driver account. Use Sign in as driver below.';

  @override
  String get errorAdminAccount =>
      'This is an admin account. Go back to the admin sign in.';

  @override
  String get loginDriverPrompt => 'Driving a vehicle today?';

  @override
  String get loginAsDriver => 'Sign in as driver';

  @override
  String get loginAsAdmin => 'Fleet admin? Sign in here';

  @override
  String get driverLoginTitle => 'Driver sign in';

  @override
  String get driverLoginSubtitle =>
      'Sign in, then choose the vehicle you are driving.';

  @override
  String driverGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get driverChooseVehicle =>
      'Which vehicle are you driving? This phone sends its location until you end the shift.';

  @override
  String get driverSearchVehicle => 'Search by name or plate';

  @override
  String get driveTitle => 'On shift';

  @override
  String get driverEndConfirmTitle => 'End shift?';

  @override
  String get driverEndConfirmBody =>
      'The vehicle stops showing your location. Anything not sent yet is sent now.';

  @override
  String get signOutEndsShift => 'Also ends your shift';

  @override
  String get validationEmptyStopName => 'Give the stop a name.';

  @override
  String get validationAssignDayInPast =>
      'That day has passed. Pick today or a later day.';

  @override
  String validationTooManyStops(int max) {
    return 'A vehicle can have at most $max stops in a day.';
  }

  @override
  String get assignStops => 'Assign stops';

  @override
  String assignStopsTitle(String vehicle) {
    return 'Stops for $vehicle';
  }

  @override
  String get assignStopsEmpty =>
      'No stops for this day yet. Add the first with Add stop.';

  @override
  String get assignStopsHint =>
      'Drag to change the order. The driver visits them from top to bottom.';

  @override
  String get assignStopsSaved =>
      'Stops saved. The driver gets them when their list refreshes.';

  @override
  String assignStopsRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get assignStopsDiscardTitle => 'Discard changes?';

  @override
  String get assignStopsDiscardBody =>
      'Your changes to these stops are not saved yet.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get driverDestinations => 'Destinations';

  @override
  String driverDestinationsDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String driverNext(String name) {
    return 'Next: $name';
  }

  @override
  String get driverNoDestinations =>
      'No destinations for this shift yet. Add your own with Add stop.';

  @override
  String get driverAllDone => 'All destinations reached.';

  @override
  String get driverWaitingForGps => 'Waiting for GPS to plan the route.';

  @override
  String get driverPlanning => 'Planning the route…';

  @override
  String driverRouteRoad(String distance, String duration) {
    return '$distance by road, about $duration';
  }

  @override
  String driverRouteStraight(String distance, String duration) {
    return '$distance in a straight line, about $duration. Road route unavailable.';
  }

  @override
  String get driverArrived => 'Arrived';

  @override
  String driverArrivedAt(String time) {
    return 'Arrived at $time';
  }

  @override
  String get driverReroute => 'Plan again';

  @override
  String get driverShowRoute => 'Show the route';

  @override
  String get driverAddStop => 'Add stop';

  @override
  String get driverOwnStop => 'Your stop';

  @override
  String get driverRemoveStop => 'Remove stop';

  @override
  String get driverStopsOffline =>
      'Couldn\'t update the destinations. Showing the saved list.';

  @override
  String get addStopTitle => 'Add a stop';

  @override
  String get addStopHint => 'Move the map until the pin is on the place.';

  @override
  String get stopNameLabel => 'Stop name';
}
