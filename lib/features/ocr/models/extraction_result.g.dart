// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'extraction_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ExtractionResultImpl _$$ExtractionResultImplFromJson(
  Map<String, dynamic> json,
) => _$ExtractionResultImpl(
  studentName: json['studentName'] as String?,
  studentId: json['studentId'] as String?,
  headerRawText: json['headerRawText'] as String?,
  answers: (json['answers'] as List<dynamic>)
      .map((e) => ExtractedAnswer.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$$ExtractionResultImplToJson(
  _$ExtractionResultImpl instance,
) => <String, dynamic>{
  'studentName': instance.studentName,
  'studentId': instance.studentId,
  'headerRawText': instance.headerRawText,
  'answers': instance.answers,
};

_$ExtractedAnswerImpl _$$ExtractedAnswerImplFromJson(
  Map<String, dynamic> json,
) => _$ExtractedAnswerImpl(
  questionNumber: (json['questionNumber'] as num).toInt(),
  answer: json['answer'] as String,
  confidence: (json['confidence'] as num).toDouble(),
  needsReview: json['needsReview'] as bool,
  zoneId: json['zoneId'] as String,
);

Map<String, dynamic> _$$ExtractedAnswerImplToJson(
  _$ExtractedAnswerImpl instance,
) => <String, dynamic>{
  'questionNumber': instance.questionNumber,
  'answer': instance.answer,
  'confidence': instance.confidence,
  'needsReview': instance.needsReview,
  'zoneId': instance.zoneId,
};
