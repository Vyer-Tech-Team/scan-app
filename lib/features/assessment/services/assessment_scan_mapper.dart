import 'package:uuid/uuid.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/services/scan_failure.dart';

const _uuid = Uuid();

/// Convert the JSON returned by StudentLens `/assessments/scan` into an
/// [AssessmentTemplate]. Pure function — no I/O, only DateTime.now() for
/// timestamps.
///
/// Throws [NoQuestionsDetected] when the response has no questions.
AssessmentTemplate mapScanResponse(Map<String, dynamic> json) {
  final rawQuestions = (json['questions'] as List? ?? const []);
  if (rawQuestions.isEmpty) {
    throw const NoQuestionsDetected();
  }

  final skill = (json['skill'] as String?) ?? 'Math';
  final title = json['title'] as String?;
  final name = (title != null && title.isNotEmpty) ? title : skill;

  final questions = rawQuestions
      .cast<Map<String, dynamic>>()
      .map(_mapQuestion)
      .toList();

  final zone = TemplateZone(
    id: _uuid.v4(),
    type: ZoneType.shortAnswer,
    label: 'Answers',
    rect: const ZoneRect(left: 0, top: 0, width: 1, height: 1),
    questionRange: QuestionRange(
      start: questions.first.number,
      end: questions.last.number,
    ),
  );

  final now = DateTime.now();
  return AssessmentTemplate(
    id: _uuid.v4(),
    name: name,
    subject: skill,
    zones: [zone],
    questions: questions,
    gradingScheme: GradingScheme.simple,
    gradeThresholds: const {'A': 90, 'B': 80, 'C': 70, 'D': 60},
    createdAt: now,
    updatedAt: now,
    testId: json['test_id'] as String?,
    bankId: json['bank_id'] is int ? json['bank_id'] as int : null,
  );
}

Question _mapQuestion(Map<String, dynamic> raw) {
  return Question(
    id: _uuid.v4(),
    number: raw['number'] as int,
    type: QuestionType.shortAnswer,
    correctAnswer: _stringifyAnswer(raw['correct_answer']),
    expression: raw['expression'] as String?,
    points: 1.0,
  );
}

/// Stringify the numeric `correct_answer` so an integer renders as "156"
/// (not "156.0") while non-integer floats keep their decimals.
String _stringifyAnswer(Object? value) {
  if (value == null) return '';
  if (value is int) return value.toString();
  if (value is double) {
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }
  return value.toString();
}
