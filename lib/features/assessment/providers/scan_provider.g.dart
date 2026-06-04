// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scan_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$assessmentScanServiceHash() =>
    r'60ec60cd902601aff94a26b8838c7621a30d0e8b';

/// See also [assessmentScanService].
@ProviderFor(assessmentScanService)
final assessmentScanServiceProvider = Provider<AssessmentScanService>.internal(
  assessmentScanService,
  name: r'assessmentScanServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$assessmentScanServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AssessmentScanServiceRef = ProviderRef<AssessmentScanService>;
String _$templateScanHash() => r'd1ddd40879643abf9752d5faa117bc3e413f6afc';

/// Drives the photo-to-template scan from camera UI. State transitions:
///   data(null)            initial
///   loading               after scan() called
///   data(template)        on success
///   error(ScanFailure)    on failure
///
/// `keepAlive: true` — the result is consumed on a later screen
/// (TemplateEditorScreen), same lifecycle reason as CapturedImage.
///
/// Copied from [TemplateScan].
@ProviderFor(TemplateScan)
final templateScanProvider =
    NotifierProvider<TemplateScan, AsyncValue<AssessmentTemplate?>>.internal(
      TemplateScan.new,
      name: r'templateScanProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$templateScanHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$TemplateScan = Notifier<AsyncValue<AssessmentTemplate?>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
