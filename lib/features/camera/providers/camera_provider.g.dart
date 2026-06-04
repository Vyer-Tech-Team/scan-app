// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'camera_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$capturedImageHash() => r'8e596ba41e93980d3ccaaf63f4ec10138167daf6';

/// Stores the raw image bytes captured by the camera or gallery picker.
///
/// `keepAlive: true` is REQUIRED. The capture flow writes via
/// `ref.read(...).setImage(bytes)` from CameraScreen and then navigates to
/// PreviewScreen; `ref.read` does not subscribe, so an auto-dispose provider
/// is torn down between the write and PreviewScreen's first `watch`,
/// surfacing as "No image captured" on every capture.
///
/// Copied from [CapturedImage].
@ProviderFor(CapturedImage)
final capturedImageProvider =
    NotifierProvider<CapturedImage, Uint8List?>.internal(
      CapturedImage.new,
      name: r'capturedImageProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$capturedImageHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$CapturedImage = Notifier<Uint8List?>;
String _$enhancedImageHash() => r'b658ff6d51583f2f4f52f896e4ba04cbb02de23b';

/// Stores the enhanced (processed) image bytes ready for OCR.
///
/// Kept alive for the same reason as [CapturedImage] — populated via
/// `ref.read` from one screen and consumed via `watch` from another.
///
/// Copied from [EnhancedImage].
@ProviderFor(EnhancedImage)
final enhancedImageProvider =
    NotifierProvider<EnhancedImage, Uint8List?>.internal(
      EnhancedImage.new,
      name: r'enhancedImageProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$enhancedImageHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$EnhancedImage = Notifier<Uint8List?>;
String _$selectedTemplateHash() => r'2e8efa8448075d85dac308e5a0b113c23f43cb7d';

/// Stores the selected template during the scan flow.
///
/// Kept alive for the same reason as [CapturedImage] — the scan workflow
/// writes the selection on one screen and reads it from later screens.
///
/// Copied from [SelectedTemplate].
@ProviderFor(SelectedTemplate)
final selectedTemplateProvider =
    NotifierProvider<SelectedTemplate, AssessmentTemplate?>.internal(
      SelectedTemplate.new,
      name: r'selectedTemplateProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$selectedTemplateHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SelectedTemplate = Notifier<AssessmentTemplate?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
