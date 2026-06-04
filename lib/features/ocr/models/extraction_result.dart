import 'package:freezed_annotation/freezed_annotation.dart';

part 'extraction_result.freezed.dart';
part 'extraction_result.g.dart';

@freezed
class ExtractionResult with _$ExtractionResult {
  const factory ExtractionResult({
    String? studentName,
    String? studentId,
    String? headerRawText,
    required List<ExtractedAnswer> answers,
  }) = _ExtractionResult;

  factory ExtractionResult.fromJson(Map<String, dynamic> json) =>
      _$ExtractionResultFromJson(json);
}

@freezed
class ExtractedAnswer with _$ExtractedAnswer {
  const factory ExtractedAnswer({
    required int questionNumber,
    required String answer,
    required double confidence,
    required bool needsReview,
    required String zoneId,
  }) = _ExtractedAnswer;

  factory ExtractedAnswer.fromJson(Map<String, dynamic> json) =>
      _$ExtractedAnswerFromJson(json);
}
