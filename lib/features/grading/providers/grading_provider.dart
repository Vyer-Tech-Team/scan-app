import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/grading/models/grading_result.dart';
import 'package:assessment_scanner/features/grading/services/grading_engine.dart';
import 'package:assessment_scanner/features/ocr/models/extraction_result.dart';

part 'grading_provider.g.dart';

/// `keepAlive: true` — `grade()` is called from one screen and the
/// resulting `GradingResult` is consumed from a later screen
/// (ResultScreen). Auto-dispose drops the state between push and read,
/// same failure pattern as [OcrNotifier].
@Riverpod(keepAlive: true)
class GradingNotifier extends _$GradingNotifier {
  final _engine = GradingEngine();

  @override
  GradingResult? build() => null;

  GradingResult grade({
    required AssessmentTemplate template,
    required ExtractionResult extraction,
  }) {
    final result = _engine.grade(template: template, extraction: extraction);
    state = result;
    return result;
  }

  void reset() {
    state = null;
  }
}
