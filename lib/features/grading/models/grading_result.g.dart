// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'grading_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$GradingResultImpl _$$GradingResultImplFromJson(Map<String, dynamic> json) =>
    _$GradingResultImpl(
      id: json['id'] as String,
      templateId: json['templateId'] as String,
      templateName: json['templateName'] as String,
      studentName: json['studentName'] as String?,
      studentId: json['studentId'] as String?,
      extractedHeaderText: json['extractedHeaderText'] as String?,
      answers: (json['answers'] as List<dynamic>)
          .map((e) => AnswerResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalScore: (json['totalScore'] as num).toDouble(),
      maxScore: (json['maxScore'] as num).toDouble(),
      percentage: (json['percentage'] as num).toDouble(),
      letterGrade: json['letterGrade'] as String,
      scannedAt: DateTime.parse(json['scannedAt'] as String),
    );

Map<String, dynamic> _$$GradingResultImplToJson(_$GradingResultImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'templateId': instance.templateId,
      'templateName': instance.templateName,
      'studentName': instance.studentName,
      'studentId': instance.studentId,
      'extractedHeaderText': instance.extractedHeaderText,
      'answers': instance.answers,
      'totalScore': instance.totalScore,
      'maxScore': instance.maxScore,
      'percentage': instance.percentage,
      'letterGrade': instance.letterGrade,
      'scannedAt': instance.scannedAt.toIso8601String(),
    };

_$AnswerResultImpl _$$AnswerResultImplFromJson(Map<String, dynamic> json) =>
    _$AnswerResultImpl(
      questionNumber: (json['questionNumber'] as num).toInt(),
      extractedAnswer: json['extractedAnswer'] as String,
      correctAnswer: json['correctAnswer'] as String,
      isCorrect: json['isCorrect'] as bool,
      confidence: (json['confidence'] as num).toDouble(),
      status: $enumDecode(_$AnswerStatusEnumMap, json['status']),
    );

Map<String, dynamic> _$$AnswerResultImplToJson(_$AnswerResultImpl instance) =>
    <String, dynamic>{
      'questionNumber': instance.questionNumber,
      'extractedAnswer': instance.extractedAnswer,
      'correctAnswer': instance.correctAnswer,
      'isCorrect': instance.isCorrect,
      'confidence': instance.confidence,
      'status': _$AnswerStatusEnumMap[instance.status]!,
    };

const _$AnswerStatusEnumMap = {
  AnswerStatus.correct: 'correct',
  AnswerStatus.incorrect: 'incorrect',
  AnswerStatus.unreadable: 'unreadable',
};
