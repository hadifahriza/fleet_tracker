// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_report_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The day on screen, as local midnight. Starts at today.

@ProviderFor(ReportDay)
final reportDayProvider = ReportDayProvider._();

/// The day on screen, as local midnight. Starts at today.
final class ReportDayProvider extends $NotifierProvider<ReportDay, DateTime> {
  /// The day on screen, as local midnight. Starts at today.
  ReportDayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reportDayProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reportDayHash();

  @$internal
  @override
  ReportDay create() => ReportDay();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$reportDayHash() => r'2da658785b3b491fc28678f41a1403bb5a9d6c76';

/// The day on screen, as local midnight. Starts at today.

abstract class _$ReportDay extends $Notifier<DateTime> {
  DateTime build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<DateTime, DateTime>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime, DateTime>,
              DateTime,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// The report for [reportDayProvider]. Failures are thrown so the page can
/// show them with `asFailure`, like every other screen.

@ProviderFor(dailyReport)
final dailyReportProvider = DailyReportProvider._();

/// The report for [reportDayProvider]. Failures are thrown so the page can
/// show them with `asFailure`, like every other screen.

final class DailyReportProvider
    extends
        $FunctionalProvider<
          AsyncValue<DailyReport>,
          DailyReport,
          FutureOr<DailyReport>
        >
    with $FutureModifier<DailyReport>, $FutureProvider<DailyReport> {
  /// The report for [reportDayProvider]. Failures are thrown so the page can
  /// show them with `asFailure`, like every other screen.
  DailyReportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyReportProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyReportHash();

  @$internal
  @override
  $FutureProviderElement<DailyReport> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<DailyReport> create(Ref ref) {
    return dailyReport(ref);
  }
}

String _$dailyReportHash() => r'6984b9f2702e06c18bbb0c07853561576eeee893';

/// True while a CSV export is being written and shared.

@ProviderFor(ReportExport)
final reportExportProvider = ReportExportProvider._();

/// True while a CSV export is being written and shared.
final class ReportExportProvider extends $NotifierProvider<ReportExport, bool> {
  /// True while a CSV export is being written and shared.
  ReportExportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reportExportProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reportExportHash();

  @$internal
  @override
  ReportExport create() => ReportExport();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$reportExportHash() => r'3dc9243ecf8e4a7aa30b7c1272fe7e9474f124a7';

/// True while a CSV export is being written and shared.

abstract class _$ReportExport extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
