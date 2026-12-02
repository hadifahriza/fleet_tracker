/// A closed time interval. Pure Dart replacement for Flutter's
/// `DateTimeRange` so the domain does not import Flutter.
class TimeRange {
  TimeRange(this.start, this.end);

  /// The 24 hours ending at [now].
  factory TimeRange.last24Hours(DateTime now) =>
      TimeRange(now.subtract(const Duration(hours: 24)), now);

  /// From local midnight until [now].
  factory TimeRange.today(DateTime now) =>
      TimeRange(DateTime(now.year, now.month, now.day), now);

  /// A full calendar day.
  factory TimeRange.day(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    return TimeRange(start, start.add(const Duration(days: 1)));
  }

  final DateTime start;
  final DateTime end;

  Duration get duration => end.difference(start);

  @override
  bool operator ==(Object other) =>
      other is TimeRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}
