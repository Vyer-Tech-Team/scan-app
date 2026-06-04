// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assessment_template.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AssessmentTemplateImpl _$$AssessmentTemplateImplFromJson(
  Map<String, dynamic> json,
) => _$AssessmentTemplateImpl(
  id: json['id'] as String,
  name: json['name'] as String,
  subject: json['subject'] as String,
  zones: (json['zones'] as List<dynamic>)
      .map((e) => TemplateZone.fromJson(e as Map<String, dynamic>))
      .toList(),
  questions: (json['questions'] as List<dynamic>)
      .map((e) => Question.fromJson(e as Map<String, dynamic>))
      .toList(),
  gradingScheme: $enumDecode(_$GradingSchemeEnumMap, json['gradingScheme']),
  gradeThresholds: (json['gradeThresholds'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(k, (e as num).toDouble()),
  ),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  testId: json['testId'] as String?,
  bankId: (json['bankId'] as num?)?.toInt(),
);

Map<String, dynamic> _$$AssessmentTemplateImplToJson(
  _$AssessmentTemplateImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'subject': instance.subject,
  'zones': instance.zones,
  'questions': instance.questions,
  'gradingScheme': _$GradingSchemeEnumMap[instance.gradingScheme]!,
  'gradeThresholds': instance.gradeThresholds,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  if (instance.testId case final value?) 'testId': value,
  if (instance.bankId case final value?) 'bankId': value,
};

const _$GradingSchemeEnumMap = {
  GradingScheme.simple: 'simple',
  GradingScheme.weighted: 'weighted',
};

_$TemplateZoneImpl _$$TemplateZoneImplFromJson(Map<String, dynamic> json) =>
    _$TemplateZoneImpl(
      id: json['id'] as String,
      type: $enumDecode(_$ZoneTypeEnumMap, json['type']),
      label: json['label'] as String,
      rect: ZoneRect.fromJson(json['rect'] as Map<String, dynamic>),
      questionRange: json['questionRange'] == null
          ? null
          : QuestionRange.fromJson(
              json['questionRange'] as Map<String, dynamic>,
            ),
      headerConfig: json['headerConfig'] == null
          ? null
          : HeaderConfig.fromJson(json['headerConfig'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$TemplateZoneImplToJson(_$TemplateZoneImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$ZoneTypeEnumMap[instance.type]!,
      'label': instance.label,
      'rect': instance.rect,
      'questionRange': instance.questionRange,
      'headerConfig': instance.headerConfig,
    };

const _$ZoneTypeEnumMap = {
  ZoneType.header: 'header',
  ZoneType.mcq: 'mcq',
  ZoneType.shortAnswer: 'shortAnswer',
};

_$ZoneRectImpl _$$ZoneRectImplFromJson(Map<String, dynamic> json) =>
    _$ZoneRectImpl(
      left: (json['left'] as num).toDouble(),
      top: (json['top'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
    );

Map<String, dynamic> _$$ZoneRectImplToJson(_$ZoneRectImpl instance) =>
    <String, dynamic>{
      'left': instance.left,
      'top': instance.top,
      'width': instance.width,
      'height': instance.height,
    };

_$QuestionRangeImpl _$$QuestionRangeImplFromJson(Map<String, dynamic> json) =>
    _$QuestionRangeImpl(
      start: (json['start'] as num).toInt(),
      end: (json['end'] as num).toInt(),
    );

Map<String, dynamic> _$$QuestionRangeImplToJson(_$QuestionRangeImpl instance) =>
    <String, dynamic>{'start': instance.start, 'end': instance.end};

_$HeaderConfigImpl _$$HeaderConfigImplFromJson(Map<String, dynamic> json) =>
    _$HeaderConfigImpl(
      nameLineIndex: (json['nameLineIndex'] as num?)?.toInt() ?? 0,
      idLineIndex: (json['idLineIndex'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$HeaderConfigImplToJson(_$HeaderConfigImpl instance) =>
    <String, dynamic>{
      'nameLineIndex': instance.nameLineIndex,
      'idLineIndex': instance.idLineIndex,
    };

_$QuestionImpl _$$QuestionImplFromJson(Map<String, dynamic> json) =>
    _$QuestionImpl(
      id: json['id'] as String,
      number: (json['number'] as num).toInt(),
      type: $enumDecode(_$QuestionTypeEnumMap, json['type']),
      correctAnswer: json['correctAnswer'] as String,
      points: (json['points'] as num?)?.toDouble() ?? 1.0,
      expression: json['expression'] as String?,
    );

Map<String, dynamic> _$$QuestionImplToJson(_$QuestionImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'type': _$QuestionTypeEnumMap[instance.type]!,
      'correctAnswer': instance.correctAnswer,
      'points': instance.points,
      if (instance.expression case final value?) 'expression': value,
    };

const _$QuestionTypeEnumMap = {
  QuestionType.mcq: 'mcq',
  QuestionType.shortAnswer: 'shortAnswer',
  QuestionType.trueFalse: 'trueFalse',
};
