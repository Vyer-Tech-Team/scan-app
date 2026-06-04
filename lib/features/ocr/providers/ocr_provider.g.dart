// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ocr_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$ocrNotifierHash() => r'1ff2c60518f69e746bc53c41c025d0371f56cdf9';

/// `keepAlive: true` is REQUIRED. OCR runs on SelectTemplateScreen via
/// `ref.read(...).processImage(...)` and then the flow navigates to
/// ReviewScreen which reads the result via `watch`. `ref.read` does not
/// subscribe, so an auto-dispose notifier is torn down between the write
/// and ReviewScreen's first watch, surfacing as
/// "No extraction data available".
///
/// Copied from [OcrNotifier].
@ProviderFor(OcrNotifier)
final ocrNotifierProvider =
    NotifierProvider<OcrNotifier, AsyncValue<ExtractionResult?>>.internal(
      OcrNotifier.new,
      name: r'ocrNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$ocrNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$OcrNotifier = Notifier<AsyncValue<ExtractionResult?>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
