import 'package:freezed_annotation/freezed_annotation.dart';

part 'grading_result.freezed.dart';
part 'grading_result.g.dart';

enum AnswerStatus { correct, incorrect, unreadable }

@freezed
class GradingResult with _$GradingResult {
  const factory GradingResult({
    required String id,
    required String templateId,
    required String templateName,
    String? studentName,
    String? studentId,
    String? extractedHeaderText,
    required List<AnswerResult> answers,
    required double totalScore,
    required double maxScore,
    required double percentage,
    required String letterGrade,
    required DateTime scannedAt,
  }) = _GradingResult;

  factory GradingResult.fromJson(Map<String, dynamic> json) =>
      _$GradingResultFromJson(json);
}

@freezed
class AnswerResult with _$AnswerResult {
  const factory AnswerResult({
    required int questionNumber,
    required String extractedAnswer,
    required String correctAnswer,
    required bool isCorrect,
    required double confidence,
    required AnswerStatus status,
  }) = _AnswerResult;

  factory AnswerResult.fromJson(Map<String, dynamic> json) =>
      _$AnswerResultFromJson(json);
}
