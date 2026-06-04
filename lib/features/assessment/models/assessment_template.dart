import 'package:freezed_annotation/freezed_annotation.dart';

part 'assessment_template.freezed.dart';
part 'assessment_template.g.dart';

enum ZoneType { header, mcq, shortAnswer }
enum QuestionType { mcq, shortAnswer, trueFalse }
enum GradingScheme { simple, weighted }

@freezed
class AssessmentTemplate with _$AssessmentTemplate {
  const factory AssessmentTemplate({
    required String id,
    required String name,
    required String subject,
    required List<TemplateZone> zones,
    required List<Question> questions,
    required GradingScheme gradingScheme,
    required Map<String, double> gradeThresholds,
    required DateTime createdAt,
    required DateTime updatedAt,
    // ignore: invalid_annotation_target
    @JsonKey(includeIfNull: false) String? testId,
    // ignore: invalid_annotation_target
    @JsonKey(includeIfNull: false) int? bankId,
  }) = _AssessmentTemplate;

  factory AssessmentTemplate.fromJson(Map<String, dynamic> json) =>
      _$AssessmentTemplateFromJson(json);
}

@freezed
class TemplateZone with _$TemplateZone {
  const factory TemplateZone({
    required String id,
    required ZoneType type,
    required String label,
    required ZoneRect rect,
    QuestionRange? questionRange,
    HeaderConfig? headerConfig,
  }) = _TemplateZone;

  factory TemplateZone.fromJson(Map<String, dynamic> json) =>
      _$TemplateZoneFromJson(json);
}

@freezed
class ZoneRect with _$ZoneRect {
  const factory ZoneRect({
    required double left,
    required double top,
    required double width,
    required double height,
  }) = _ZoneRect;

  factory ZoneRect.fromJson(Map<String, dynamic> json) =>
      _$ZoneRectFromJson(json);
}

@freezed
class QuestionRange with _$QuestionRange {
  const factory QuestionRange({
    required int start,
    required int end,
  }) = _QuestionRange;

  factory QuestionRange.fromJson(Map<String, dynamic> json) =>
      _$QuestionRangeFromJson(json);
}

@freezed
class HeaderConfig with _$HeaderConfig {
  const factory HeaderConfig({
    @Default(0) int nameLineIndex,
    int? idLineIndex,
  }) = _HeaderConfig;

  factory HeaderConfig.fromJson(Map<String, dynamic> json) =>
      _$HeaderConfigFromJson(json);
}

@freezed
class Question with _$Question {
  const factory Question({
    required String id,
    required int number,
    required QuestionType type,
    required String correctAnswer,
    @Default(1.0) double points,
    // ignore: invalid_annotation_target
    @JsonKey(includeIfNull: false) String? expression,
  }) = _Question;

  factory Question.fromJson(Map<String, dynamic> json) =>
      _$QuestionFromJson(json);
}
