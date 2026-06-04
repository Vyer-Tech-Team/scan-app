import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/ocr/models/extraction_result.dart';
import 'package:assessment_scanner/features/ocr/services/ml_kit_ocr_service.dart';

part 'ocr_provider.g.dart';

/// `keepAlive: true` is REQUIRED. OCR runs on SelectTemplateScreen via
/// `ref.read(...).processImage(...)` and then the flow navigates to
/// ReviewScreen which reads the result via `watch`. `ref.read` does not
/// subscribe, so an auto-dispose notifier is torn down between the write
/// and ReviewScreen's first watch, surfacing as
/// "No extraction data available".
@Riverpod(keepAlive: true)
class OcrNotifier extends _$OcrNotifier {
  late final MlKitOcrService _ocrService;

  @override
  AsyncValue<ExtractionResult?> build() {
    _ocrService = MlKitOcrService();
    ref.onDispose(() => _ocrService.dispose());
    return const AsyncData(null);
  }

  Future<void> processImage({
    required Uint8List imageBytes,
    required AssessmentTemplate template,
  }) async {
    state = const AsyncLoading();
    try {
      final result = await _ocrService.processImage(imageBytes: imageBytes, template: template);
      state = AsyncData(result);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  void updateAnswer(int questionNumber, String newAnswer) {
    final current = state.valueOrNull;
    if (current == null) return;
    final updatedAnswers = current.answers.map((a) {
      if (a.questionNumber == questionNumber) return a.copyWith(answer: newAnswer, needsReview: false);
      return a;
    }).toList();
    state = AsyncData(current.copyWith(answers: updatedAnswers));
  }

  void reset() {
    state = const AsyncData(null);
  }
}
