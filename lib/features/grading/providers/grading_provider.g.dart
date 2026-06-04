// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'grading_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$gradingNotifierHash() => r'cd510d5541bda6226c79f039f8a9bc3200eaaf8b';

/// `keepAlive: true` — `grade()` is called from one screen and the
/// resulting `GradingResult` is consumed from a later screen
/// (ResultScreen). Auto-dispose drops the state between push and read,
/// same failure pattern as [OcrNotifier].
///
/// Copied from [GradingNotifier].
@ProviderFor(GradingNotifier)
final gradingNotifierProvider =
    NotifierProvider<GradingNotifier, GradingResult?>.internal(
      GradingNotifier.new,
      name: r'gradingNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$gradingNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$GradingNotifier = Notifier<GradingResult?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
