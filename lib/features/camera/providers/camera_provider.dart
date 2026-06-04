import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';

part 'camera_provider.g.dart';

/// Stores the raw image bytes captured by the camera or gallery picker.
///
/// `keepAlive: true` is REQUIRED. The capture flow writes via
/// `ref.read(...).setImage(bytes)` from CameraScreen and then navigates to
/// PreviewScreen; `ref.read` does not subscribe, so an auto-dispose provider
/// is torn down between the write and PreviewScreen's first `watch`,
/// surfacing as "No image captured" on every capture.
@Riverpod(keepAlive: true)
class CapturedImage extends _$CapturedImage {
  @override
  Uint8List? build() => null;

  void setImage(Uint8List bytes) {
    state = bytes;
  }

  void clear() {
    state = null;
  }
}

/// Stores the enhanced (processed) image bytes ready for OCR.
///
/// Kept alive for the same reason as [CapturedImage] — populated via
/// `ref.read` from one screen and consumed via `watch` from another.
@Riverpod(keepAlive: true)
class EnhancedImage extends _$EnhancedImage {
  @override
  Uint8List? build() => null;

  void setImage(Uint8List bytes) {
    state = bytes;
  }

  void clear() {
    state = null;
  }
}

/// Stores the selected template during the scan flow.
///
/// Kept alive for the same reason as [CapturedImage] — the scan workflow
/// writes the selection on one screen and reads it from later screens.
@Riverpod(keepAlive: true)
class SelectedTemplate extends _$SelectedTemplate {
  @override
  AssessmentTemplate? build() => null;

  void select(AssessmentTemplate template) {
    state = template;
  }

  void clear() {
    state = null;
  }
}
