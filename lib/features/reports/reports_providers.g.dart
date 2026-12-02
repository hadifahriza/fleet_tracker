// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reports_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(buildDailyReportUseCase)
final buildDailyReportUseCaseProvider = BuildDailyReportUseCaseProvider._();

final class BuildDailyReportUseCaseProvider
    extends
        $FunctionalProvider<
          BuildDailyReport,
          BuildDailyReport,
          BuildDailyReport
        >
    with $Provider<BuildDailyReport> {
  BuildDailyReportUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'buildDailyReportUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$buildDailyReportUseCaseHash();

  @$internal
  @override
  $ProviderElement<BuildDailyReport> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BuildDailyReport create(Ref ref) {
    return buildDailyReportUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BuildDailyReport value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BuildDailyReport>(value),
    );
  }
}

String _$buildDailyReportUseCaseHash() =>
    r'01ace506d82352fab43ee2d4c8944f4220844421';

@ProviderFor(reportExportRepository)
final reportExportRepositoryProvider = ReportExportRepositoryProvider._();

final class ReportExportRepositoryProvider
    extends
        $FunctionalProvider<
          ReportExportRepository,
          ReportExportRepository,
          ReportExportRepository
        >
    with $Provider<ReportExportRepository> {
  ReportExportRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reportExportRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reportExportRepositoryHash();

  @$internal
  @override
  $ProviderElement<ReportExportRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReportExportRepository create(Ref ref) {
    return reportExportRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReportExportRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReportExportRepository>(value),
    );
  }
}

String _$reportExportRepositoryHash() =>
    r'be44e86416539988f986fc4304eaa9ad363c48be';

@ProviderFor(exportDailyReportUseCase)
final exportDailyReportUseCaseProvider = ExportDailyReportUseCaseProvider._();

final class ExportDailyReportUseCaseProvider
    extends
        $FunctionalProvider<
          ExportDailyReport,
          ExportDailyReport,
          ExportDailyReport
        >
    with $Provider<ExportDailyReport> {
  ExportDailyReportUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exportDailyReportUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exportDailyReportUseCaseHash();

  @$internal
  @override
  $ProviderElement<ExportDailyReport> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ExportDailyReport create(Ref ref) {
    return exportDailyReportUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExportDailyReport value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExportDailyReport>(value),
    );
  }
}

String _$exportDailyReportUseCaseHash() =>
    r'80de1848362cb7a750801154da97e9ed55d4dafa';
