import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Fleet Tracker'**
  String get appTitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See every vehicle in your fleet, live.'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @demoAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Demo account: {email} / {password}'**
  String demoAccountHint(String email, String password);

  /// No description provided for @useDemoAccount.
  ///
  /// In en, this message translates to:
  /// **'Use demo account'**
  String get useDemoAccount;

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navMap;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @statusMoving.
  ///
  /// In en, this message translates to:
  /// **'Moving'**
  String get statusMoving;

  /// No description provided for @statusIdle.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get statusIdle;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get statusOffline;

  /// No description provided for @statusCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {status}'**
  String statusCount(int count, String status);

  /// No description provided for @vehicleMarkerLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}, {status}'**
  String vehicleMarkerLabel(String name, String status);

  /// No description provided for @mapConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to your fleet…'**
  String get mapConnecting;

  /// No description provided for @mapReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Connection lost. Reconnecting…'**
  String get mapReconnecting;

  /// No description provided for @mapEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No vehicles reporting'**
  String get mapEmptyTitle;

  /// No description provided for @mapEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Vehicles appear on the map as soon as they send their first position.'**
  String get mapEmptyBody;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'Show my location'**
  String get myLocation;

  /// No description provided for @turnOnSimulator.
  ///
  /// In en, this message translates to:
  /// **'Turn on simulator'**
  String get turnOnSimulator;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @turnOnLocation.
  ///
  /// In en, this message translates to:
  /// **'Turn on location'**
  String get turnOnLocation;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @locationRationaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Use your location?'**
  String get locationRationaleTitle;

  /// No description provided for @locationRationaleBody.
  ///
  /// In en, this message translates to:
  /// **'Fleet Tracker uses this device\'s location only to centre the map on where you are. It is not sent to the server and is never read in the background.'**
  String get locationRationaleBody;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @speedLabel.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speedLabel;

  /// No description provided for @batteryLabel.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get batteryLabel;

  /// No description provided for @lastSeenLabel.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get lastSeenLabel;

  /// No description provided for @speedValue.
  ///
  /// In en, this message translates to:
  /// **'{speed} km/h'**
  String speedValue(int speed);

  /// No description provided for @batteryValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String batteryValue(int percent);

  /// No description provided for @notReported.
  ///
  /// In en, this message translates to:
  /// **'Not reported'**
  String get notReported;

  /// No description provided for @lastSeenJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get lastSeenJustNow;

  /// No description provided for @lastSeenMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute ago} other{{minutes} minutes ago}}'**
  String lastSeenMinutes(int minutes);

  /// No description provided for @lastSeenHours.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{1 hour ago} other{{hours} hours ago}}'**
  String lastSeenHours(int hours);

  /// No description provided for @viewRouteHistory.
  ///
  /// In en, this message translates to:
  /// **'View route history'**
  String get viewRouteHistory;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Route history'**
  String get historyTitle;

  /// No description provided for @vehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicleLabel;

  /// No description provided for @historyPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a vehicle'**
  String get historyPickTitle;

  /// No description provided for @historyPickBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a vehicle and a time range to replay where it went.'**
  String get historyPickBody;

  /// No description provided for @rangeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get rangeToday;

  /// No description provided for @rangeLast24h.
  ///
  /// In en, this message translates to:
  /// **'Last 24 h'**
  String get rangeLast24h;

  /// No description provided for @rangePickDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get rangePickDate;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No route in this range'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'This vehicle did not report any position during this period.'**
  String get historyEmptyBody;

  /// No description provided for @changeRange.
  ///
  /// In en, this message translates to:
  /// **'Show last 24 h'**
  String get changeRange;

  /// No description provided for @historyLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading route…'**
  String get historyLoading;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @playbackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed {speed}×'**
  String playbackSpeed(int speed);

  /// No description provided for @distanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distanceLabel;

  /// No description provided for @tripsLabel.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get tripsLabel;

  /// No description provided for @stopsLabel.
  ///
  /// In en, this message translates to:
  /// **'Stops'**
  String get stopsLabel;

  /// No description provided for @distanceValue.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceValue(String km);

  /// No description provided for @replaySlider.
  ///
  /// In en, this message translates to:
  /// **'Replay position'**
  String get replaySlider;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @sectionDemo.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get sectionDemo;

  /// No description provided for @simulatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle simulator'**
  String get simulatorTitle;

  /// No description provided for @simulatorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show virtual vehicles instead of connecting to the server.'**
  String get simulatorSubtitle;

  /// No description provided for @simulatedVehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Simulated vehicles'**
  String get simulatedVehiclesTitle;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @sectionPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get sectionPrivacy;

  /// No description provided for @locationTitle.
  ///
  /// In en, this message translates to:
  /// **'Device location'**
  String get locationTitle;

  /// No description provided for @locationAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get locationAllowed;

  /// No description provided for @locationNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed — tap to allow'**
  String get locationNotAllowed;

  /// No description provided for @locationBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked — open system settings'**
  String get locationBlocked;

  /// No description provided for @locationServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Location is off on this device'**
  String get locationServiceOff;

  /// No description provided for @retentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Location history kept on this device'**
  String get retentionTitle;

  /// No description provided for @retentionValue.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String retentionValue(int days);

  /// No description provided for @sectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get sectionAccount;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String signedInAs(String email);

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your connection.'**
  String get errorNetwork;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem. Try again in a moment.'**
  String get errorServer;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorSessionExpired;

  /// No description provided for @errorCache.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read data stored on this device.'**
  String get errorCache;

  /// No description provided for @errorExport.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export the report on this device.'**
  String get errorExport;

  /// No description provided for @errorRealtimeNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'No live data source. Turn on the simulator, or set WS_URL in the env file.'**
  String get errorRealtimeNotConfigured;

  /// No description provided for @errorLocationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on this device.'**
  String get errorLocationServiceDisabled;

  /// No description provided for @errorLocationPermission.
  ///
  /// In en, this message translates to:
  /// **'Location permission is needed to show where you are.'**
  String get errorLocationPermission;

  /// No description provided for @errorLocationPermissionPermanent.
  ///
  /// In en, this message translates to:
  /// **'Location permission is blocked. Allow it in system settings.'**
  String get errorLocationPermissionPermanent;

  /// No description provided for @errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnexpected;

  /// No description provided for @validationEmptyEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email.'**
  String get validationEmptyEmail;

  /// No description provided for @validationInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get validationInvalidEmail;

  /// No description provided for @validationEmptyPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get validationEmptyPassword;

  /// No description provided for @validationInvalidTimeRange.
  ///
  /// In en, this message translates to:
  /// **'The end of the range must be after the start.'**
  String get validationInvalidTimeRange;

  /// No description provided for @validationTimeRangeTooLong.
  ///
  /// In en, this message translates to:
  /// **'Choose a range of 7 days or less.'**
  String get validationTimeRangeTooLong;

  /// No description provided for @validationVehicleCountOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Choose between 1 and 500 vehicles.'**
  String get validationVehicleCountOutOfRange;

  /// No description provided for @validationEmptyGeofenceName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for the zone.'**
  String get validationEmptyGeofenceName;

  /// No description provided for @validationGeofenceRadiusOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Choose a radius between 10 m and 50 km.'**
  String get validationGeofenceRadiusOutOfRange;

  /// No description provided for @validationPolygonTooFewVertices.
  ///
  /// In en, this message translates to:
  /// **'A zone needs at least 3 points.'**
  String get validationPolygonTooFewVertices;

  /// No description provided for @validationPolygonSelfIntersecting.
  ///
  /// In en, this message translates to:
  /// **'The zone\'s edges must not cross each other.'**
  String get validationPolygonSelfIntersecting;

  /// No description provided for @validationReportDayInFuture.
  ///
  /// In en, this message translates to:
  /// **'Choose today or an earlier day.'**
  String get validationReportDayInFuture;

  /// No description provided for @navZones.
  ///
  /// In en, this message translates to:
  /// **'Zones'**
  String get navZones;

  /// No description provided for @zonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Zones'**
  String get zonesTitle;

  /// No description provided for @zonesTabList.
  ///
  /// In en, this message translates to:
  /// **'Zones'**
  String get zonesTabList;

  /// No description provided for @zonesTabActivity.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get zonesTabActivity;

  /// No description provided for @zonesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No zones yet'**
  String get zonesEmptyTitle;

  /// No description provided for @zonesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Draw a zone to see when vehicles enter or leave it.'**
  String get zonesEmptyBody;

  /// No description provided for @newZone.
  ///
  /// In en, this message translates to:
  /// **'New zone'**
  String get newZone;

  /// No description provided for @editZone.
  ///
  /// In en, this message translates to:
  /// **'Edit zone'**
  String get editZone;

  /// No description provided for @zoneCircleSummary.
  ///
  /// In en, this message translates to:
  /// **'Circle · {radius}'**
  String zoneCircleSummary(String radius);

  /// No description provided for @zonePolygonSummary.
  ///
  /// In en, this message translates to:
  /// **'Polygon · {count} points'**
  String zonePolygonSummary(int count);

  /// No description provided for @zoneShapeCircle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get zoneShapeCircle;

  /// No description provided for @zoneShapePolygon.
  ///
  /// In en, this message translates to:
  /// **'Polygon'**
  String get zoneShapePolygon;

  /// No description provided for @zoneNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Zone name'**
  String get zoneNameLabel;

  /// No description provided for @zoneRadiusLabel.
  ///
  /// In en, this message translates to:
  /// **'Radius: {radius}'**
  String zoneRadiusLabel(String radius);

  /// No description provided for @zoneCircleHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to place the centre.'**
  String get zoneCircleHint;

  /// No description provided for @zonePolygonHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to add points ({count} so far).'**
  String zonePolygonHint(int count);

  /// No description provided for @undoPoint.
  ///
  /// In en, this message translates to:
  /// **'Undo last point'**
  String get undoPoint;

  /// No description provided for @clearPoints.
  ///
  /// In en, this message translates to:
  /// **'Clear points'**
  String get clearPoints;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @deleteZoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteZoneTitle(String name);

  /// No description provided for @deleteZoneBody.
  ///
  /// In en, this message translates to:
  /// **'Its enter and exit history is deleted too.'**
  String get deleteZoneBody;

  /// No description provided for @zoneNotFound.
  ///
  /// In en, this message translates to:
  /// **'This zone no longer exists.'**
  String get zoneNotFound;

  /// No description provided for @activityEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No activity today'**
  String get activityEmptyTitle;

  /// No description provided for @activityEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Entries and exits appear here as vehicles cross zone edges.'**
  String get activityEmptyBody;

  /// No description provided for @geofenceEntered.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} entered {zone}'**
  String geofenceEntered(String vehicle, String zone);

  /// No description provided for @geofenceExited.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} left {zone}'**
  String geofenceExited(String vehicle, String zone);

  /// No description provided for @geofenceMoreEvents.
  ///
  /// In en, this message translates to:
  /// **'{message} (+{count} more)'**
  String geofenceMoreEvents(String message, int count);

  /// No description provided for @distanceMeters.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String distanceMeters(int meters);

  /// No description provided for @distanceKilometers.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKilometers(String km);

  /// No description provided for @dailyReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily report'**
  String get dailyReportTitle;

  /// No description provided for @reportPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get reportPreviousDay;

  /// No description provided for @reportNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get reportNextDay;

  /// No description provided for @reportLoading.
  ///
  /// In en, this message translates to:
  /// **'Building report…'**
  String get reportLoading;

  /// No description provided for @reportEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No vehicles'**
  String get reportEmptyTitle;

  /// No description provided for @reportEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'There are no vehicles in the fleet yet.'**
  String get reportEmptyBody;

  /// No description provided for @reportFleetTitle.
  ///
  /// In en, this message translates to:
  /// **'Fleet total'**
  String get reportFleetTitle;

  /// No description provided for @reportActiveTime.
  ///
  /// In en, this message translates to:
  /// **'Active time'**
  String get reportActiveTime;

  /// No description provided for @reportAvgSpeed.
  ///
  /// In en, this message translates to:
  /// **'Avg speed'**
  String get reportAvgSpeed;

  /// No description provided for @reportReporting.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} vehicles reported'**
  String reportReporting(int count, int total);

  /// No description provided for @reportNoData.
  ///
  /// In en, this message translates to:
  /// **'No data for this day'**
  String get reportNoData;

  /// No description provided for @reportParked.
  ///
  /// In en, this message translates to:
  /// **'Parked all day'**
  String get reportParked;

  /// No description provided for @reportActive.
  ///
  /// In en, this message translates to:
  /// **'{duration} active'**
  String reportActive(String duration);

  /// No description provided for @reportTrips.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 trip} other{{count} trips}}'**
  String reportTrips(int count);

  /// No description provided for @reportStops.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stop} other{{count} stops}}'**
  String reportStops(int count);

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @trackShareMenu.
  ///
  /// In en, this message translates to:
  /// **'Export or share this route'**
  String get trackShareMenu;

  /// No description provided for @exportGpx.
  ///
  /// In en, this message translates to:
  /// **'Export GPX'**
  String get exportGpx;

  /// No description provided for @exportGeoJson.
  ///
  /// In en, this message translates to:
  /// **'Export GeoJSON'**
  String get exportGeoJson;

  /// No description provided for @createShareLink.
  ///
  /// In en, this message translates to:
  /// **'Create share link…'**
  String get createShareLink;

  /// No description provided for @shareLinkValidityTitle.
  ///
  /// In en, this message translates to:
  /// **'Link works for'**
  String get shareLinkValidityTitle;

  /// No description provided for @shareLinkOneHour.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get shareLinkOneHour;

  /// No description provided for @shareLinkOneDay.
  ///
  /// In en, this message translates to:
  /// **'24 hours'**
  String get shareLinkOneDay;

  /// No description provided for @shareLinkSevenDays.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get shareLinkSevenDays;

  /// No description provided for @shareLinkReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Share link ready'**
  String get shareLinkReadyTitle;

  /// No description provided for @shareLinkExpires.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this link can see this route until {time}.'**
  String shareLinkExpires(String time);

  /// No description provided for @shareLinkMessage.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} route: {url} (valid until {time})'**
  String shareLinkMessage(String vehicle, String url, String time);

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @validationEmptyTrack.
  ///
  /// In en, this message translates to:
  /// **'There is no route to export for this time.'**
  String get validationEmptyTrack;

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, String minutes);

  /// No description provided for @driverNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver mode is on'**
  String get driverNotificationTitle;

  /// No description provided for @driverNotificationText.
  ///
  /// In en, this message translates to:
  /// **'Sending this vehicle\'s location to the fleet.'**
  String get driverNotificationText;

  /// No description provided for @driverStart.
  ///
  /// In en, this message translates to:
  /// **'Start shift'**
  String get driverStart;

  /// No description provided for @driverEnd.
  ///
  /// In en, this message translates to:
  /// **'End shift'**
  String get driverEnd;

  /// No description provided for @driverOnShift.
  ///
  /// In en, this message translates to:
  /// **'On shift as {vehicle}'**
  String driverOnShift(String vehicle);

  /// No description provided for @driverSince.
  ///
  /// In en, this message translates to:
  /// **'Since {time}'**
  String driverSince(String time);

  /// No description provided for @driverQueued.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Everything sent} =1{1 location waiting to upload} other{{count} locations waiting to upload}}'**
  String driverQueued(int count);

  /// No description provided for @driverLastSent.
  ///
  /// In en, this message translates to:
  /// **'Last sent at {time}'**
  String driverLastSent(String time);

  /// No description provided for @driverNothingSent.
  ///
  /// In en, this message translates to:
  /// **'Nothing sent yet'**
  String get driverNothingSent;

  /// No description provided for @driverSendNow.
  ///
  /// In en, this message translates to:
  /// **'Send now'**
  String get driverSendNow;

  /// No description provided for @driverRetrying.
  ///
  /// In en, this message translates to:
  /// **'Will try again automatically.'**
  String get driverRetrying;

  /// No description provided for @driverForegroundOnly.
  ///
  /// In en, this message translates to:
  /// **'Sending only while the app is open'**
  String get driverForegroundOnly;

  /// No description provided for @driverForegroundOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'Allow location \"All the time\" to keep sending in the background.'**
  String get driverForegroundOnlyBody;

  /// No description provided for @driverBackgroundTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep sending in the background?'**
  String get driverBackgroundTitle;

  /// No description provided for @driverBackgroundBody.
  ///
  /// In en, this message translates to:
  /// **'While you\'re on shift, Fleet Tracker sends this vehicle\'s location even when the app is closed or the screen is off, so the fleet map stays up to date. It stops when you end your shift. On Android, choose \"Allow all the time\" on the next screen.'**
  String get driverBackgroundBody;

  /// No description provided for @driverOnlyWhileOpen.
  ///
  /// In en, this message translates to:
  /// **'Only while open'**
  String get driverOnlyWhileOpen;

  /// No description provided for @errorDriverAccount.
  ///
  /// In en, this message translates to:
  /// **'This is a driver account. Use Sign in as driver below.'**
  String get errorDriverAccount;

  /// No description provided for @errorAdminAccount.
  ///
  /// In en, this message translates to:
  /// **'This is an admin account. Go back to the admin sign in.'**
  String get errorAdminAccount;

  /// No description provided for @loginDriverPrompt.
  ///
  /// In en, this message translates to:
  /// **'Driving a vehicle today?'**
  String get loginDriverPrompt;

  /// No description provided for @loginAsDriver.
  ///
  /// In en, this message translates to:
  /// **'Sign in as driver'**
  String get loginAsDriver;

  /// No description provided for @loginAsAdmin.
  ///
  /// In en, this message translates to:
  /// **'Fleet admin? Sign in here'**
  String get loginAsAdmin;

  /// No description provided for @driverLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver sign in'**
  String get driverLoginTitle;

  /// No description provided for @driverLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in, then choose the vehicle you are driving.'**
  String get driverLoginSubtitle;

  /// No description provided for @driverGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String driverGreeting(String name);

  /// No description provided for @driverChooseVehicle.
  ///
  /// In en, this message translates to:
  /// **'Which vehicle are you driving? This phone sends its location until you end the shift.'**
  String get driverChooseVehicle;

  /// No description provided for @driverSearchVehicle.
  ///
  /// In en, this message translates to:
  /// **'Search by name or plate'**
  String get driverSearchVehicle;

  /// No description provided for @driveTitle.
  ///
  /// In en, this message translates to:
  /// **'On shift'**
  String get driveTitle;

  /// No description provided for @driverEndConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'End shift?'**
  String get driverEndConfirmTitle;

  /// No description provided for @driverEndConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The vehicle stops showing your location. Anything not sent yet is sent now.'**
  String get driverEndConfirmBody;

  /// No description provided for @signOutEndsShift.
  ///
  /// In en, this message translates to:
  /// **'Also ends your shift'**
  String get signOutEndsShift;

  /// No description provided for @validationEmptyStopName.
  ///
  /// In en, this message translates to:
  /// **'Give the stop a name.'**
  String get validationEmptyStopName;

  /// No description provided for @validationAssignDayInPast.
  ///
  /// In en, this message translates to:
  /// **'That day has passed. Pick today or a later day.'**
  String get validationAssignDayInPast;

  /// No description provided for @validationTooManyStops.
  ///
  /// In en, this message translates to:
  /// **'A vehicle can have at most {max} stops in a day.'**
  String validationTooManyStops(int max);

  /// No description provided for @assignStops.
  ///
  /// In en, this message translates to:
  /// **'Assign stops'**
  String get assignStops;

  /// No description provided for @assignStopsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stops for {vehicle}'**
  String assignStopsTitle(String vehicle);

  /// No description provided for @assignStopsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No stops for this day yet. Add the first with Add stop.'**
  String get assignStopsEmpty;

  /// No description provided for @assignStopsHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to change the order. The driver visits them from top to bottom.'**
  String get assignStopsHint;

  /// No description provided for @assignStopsSaved.
  ///
  /// In en, this message translates to:
  /// **'Stops saved. The driver gets them when their list refreshes.'**
  String get assignStopsSaved;

  /// No description provided for @assignStopsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String assignStopsRemove(String name);

  /// No description provided for @assignStopsDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get assignStopsDiscardTitle;

  /// No description provided for @assignStopsDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes to these stops are not saved yet.'**
  String get assignStopsDiscardBody;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @driverDestinations.
  ///
  /// In en, this message translates to:
  /// **'Destinations'**
  String get driverDestinations;

  /// No description provided for @driverDestinationsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String driverDestinationsDone(int done, int total);

  /// No description provided for @driverNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}'**
  String driverNext(String name);

  /// No description provided for @driverNoDestinations.
  ///
  /// In en, this message translates to:
  /// **'No destinations for this shift yet. Add your own with Add stop.'**
  String get driverNoDestinations;

  /// No description provided for @driverAllDone.
  ///
  /// In en, this message translates to:
  /// **'All destinations reached.'**
  String get driverAllDone;

  /// No description provided for @driverWaitingForGps.
  ///
  /// In en, this message translates to:
  /// **'Waiting for GPS to plan the route.'**
  String get driverWaitingForGps;

  /// No description provided for @driverPlanning.
  ///
  /// In en, this message translates to:
  /// **'Planning the route…'**
  String get driverPlanning;

  /// No description provided for @driverRouteRoad.
  ///
  /// In en, this message translates to:
  /// **'{distance} by road, about {duration}'**
  String driverRouteRoad(String distance, String duration);

  /// No description provided for @driverRouteStraight.
  ///
  /// In en, this message translates to:
  /// **'{distance} in a straight line, about {duration}. Road route unavailable.'**
  String driverRouteStraight(String distance, String duration);

  /// No description provided for @driverArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get driverArrived;

  /// No description provided for @driverArrivedAt.
  ///
  /// In en, this message translates to:
  /// **'Arrived at {time}'**
  String driverArrivedAt(String time);

  /// No description provided for @driverReroute.
  ///
  /// In en, this message translates to:
  /// **'Plan again'**
  String get driverReroute;

  /// No description provided for @driverShowRoute.
  ///
  /// In en, this message translates to:
  /// **'Show the route'**
  String get driverShowRoute;

  /// No description provided for @driverAddStop.
  ///
  /// In en, this message translates to:
  /// **'Add stop'**
  String get driverAddStop;

  /// No description provided for @driverOwnStop.
  ///
  /// In en, this message translates to:
  /// **'Your stop'**
  String get driverOwnStop;

  /// No description provided for @driverRemoveStop.
  ///
  /// In en, this message translates to:
  /// **'Remove stop'**
  String get driverRemoveStop;

  /// No description provided for @driverStopsOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the destinations. Showing the saved list.'**
  String get driverStopsOffline;

  /// No description provided for @addStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a stop'**
  String get addStopTitle;

  /// No description provided for @addStopHint.
  ///
  /// In en, this message translates to:
  /// **'Move the map until the pin is on the place.'**
  String get addStopHint;

  /// No description provided for @stopNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Stop name'**
  String get stopNameLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
