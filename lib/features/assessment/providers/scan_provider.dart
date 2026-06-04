import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/services/assessment_scan_service.dart';
import 'package:assessment_scanner/features/assessment/services/scan_failure.dart';

part 'scan_provider.g.dart';

@Riverpod(keepAlive: true)
AssessmentScanService assessmentScanService(Ref ref) {
  final service = AssessmentScanService();
  ref.onDispose(service.close);
  return service;
}

/// Drives the photo-to-template scan from camera UI. State transitions:
///   data(null)            initial
///   loading               after scan() called
///   data(template)        on success
///   error(ScanFailure)    on failure
///
/// `keepAlive: true` — the result is consumed on a later screen
/// (TemplateEditorScreen), same lifecycle reason as CapturedImage.
@Riverpod(keepAlive: true)
class TemplateScan extends _$TemplateScan {
  @override
  AsyncValue<AssessmentTemplate?> build() => const AsyncValue.data(null);

  Future<void> scan(Uint8List bytes) async {
    state = const AsyncValue.loading();
    try {
      final template =
          await ref.read(assessmentScanServiceProvider).scanFromPhoto(bytes);
      state = AsyncValue.data(template);
    } on ScanFailure catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void clear() => state = const AsyncValue.data(null);
}
