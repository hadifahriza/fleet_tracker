/// File formats a track can be exported in.
enum TrackFormat {
  /// GPX 1.1: opens in Google Earth, OsmAnd, Strava, QGIS and most GPS
  /// tools.
  gpx,

  /// GeoJSON (RFC 7946): for web maps, GIS tools and scripts. Also carries
  /// speed and heading per point.
  geoJson,
}

/// How long a share link stays valid. A short fixed set rather than any
/// duration: a link to where a vehicle was is location data, and forgotten
/// links should not live for months.
enum ShareLinkValidity {
  oneHour(Duration(hours: 1)),
  oneDay(Duration(days: 1)),
  sevenDays(Duration(days: 7));

  const ShareLinkValidity(this.duration);
  final Duration duration;
}

/// A read-only link to one vehicle's route for one time range, made by the
/// fleet server. Anyone with the link can open it until [expiresAt].
class ShareLink {
  const ShareLink({required this.url, required this.expiresAt});

  final Uri url;
  final DateTime expiresAt;
}
