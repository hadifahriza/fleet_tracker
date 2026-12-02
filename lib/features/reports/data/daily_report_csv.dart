import '../domain/entities/daily_report.dart';

/// Turns a [DailyReport] into CSV (RFC 4180) for spreadsheets.
///
/// The format is for machines, not for reading in the app, so it does not
/// follow the device language:
/// - English snake_case headers, so a sheet built on one export keeps
///   working for every export.
/// - `.` as the decimal separator and ISO dates (`2026-03-02`).
/// - Durations in whole minutes, which sum and chart without conversion.
/// - An empty `avg_speed_kmh` for vehicles that never moved, instead of 0,
///   so a spreadsheet `AVERAGE` skips them.
///
/// Vehicle names come from the backend, so a name starting with `=`, `+`,
/// `-`, `@`, tab or CR is prefixed with `'`. Otherwise Excel would run it
/// as a formula when the file is opened (CSV injection).
abstract final class DailyReportCsv {
  static const header = [
    'date',
    'vehicle_id',
    'vehicle_name',
    'plate_number',
    'distance_km',
    'active_minutes',
    'trips',
    'stops',
    'stopped_minutes',
    'avg_speed_kmh',
    'gps_samples',
  ];

  static String encode(DailyReport report) {
    final date = isoDate(report.day);
    final rows = [
      header,
      for (final v in report.vehicles)
        [
          date,
          v.vehicle.id,
          v.vehicle.name,
          v.vehicle.plateNumber,
          v.distanceKm.toStringAsFixed(2),
          '${v.activeTime.inMinutes}',
          '${v.tripCount}',
          '${v.stopCount}',
          '${v.stoppedTime.inMinutes}',
          v.averageSpeedKmh?.toStringAsFixed(1) ?? '',
          '${v.sampleCount}',
        ],
    ];
    return [for (final row in rows) '${row.map(_field).join(',')}\r\n'].join();
  }

  /// `yyyy-MM-dd` of [day]; also used for the export's file name.
  static String isoDate(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  static const _formulaStarts = {'=', '+', '-', '@', '\t', '\r'};

  static String _field(String value) {
    final safe = value.isNotEmpty && _formulaStarts.contains(value[0])
        ? "'$value"
        : value;
    final needsQuotes = safe.contains(RegExp('[",\r\n]'));
    return needsQuotes ? '"${safe.replaceAll('"', '""')}"' : safe;
  }
}
