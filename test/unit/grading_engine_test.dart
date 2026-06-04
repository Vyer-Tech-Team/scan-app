import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/features/grading/services/grading_engine.dart';
import 'package:assessment_scanner/features/grading/models/grading_result.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/ocr/models/extraction_result.dart';

void main() {
  late GradingEngine engine;

  setUp(() {
    engine = GradingEngine();
  });

  AssessmentTemplate makeTemplate({
    List<Question>? questions,
    GradingScheme scheme = GradingScheme.simple,
    Map<String, double>? thresholds,
  }) {
    return AssessmentTemplate(
      id: 'tpl-1', name: 'Test', subject: 'Math', zones: [],
      questions: questions ?? [
        const Question(id: 'q1', number: 1, type: QuestionType.mcq, correctAnswer: 'A'),
        const Question(id: 'q2', number: 2, type: QuestionType.mcq, correctAnswer: 'B'),
        const Question(id: 'q3', number: 3, type: QuestionType.mcq, correctAnswer: 'C'),
      ],
      gradingScheme: scheme,
      gradeThresholds: thresholds ?? {'A': 90, 'B': 80, 'C': 70, 'D': 60, 'F': 0},
      createdAt: DateTime(2026, 1, 1), updatedAt: DateTime(2026, 1, 1),
    );
  }

  group('GradingEngine.grade', () {
    test('all correct answers score 100%', () {
      final template = makeTemplate();
      final extraction = ExtractionResult(answers: [
        const ExtractedAnswer(questionNumber: 1, answer: 'A', confidence: 0.95, needsReview: false, zoneId: 'z1'),
        const ExtractedAnswer(questionNumber: 2, answer: 'B', confidence: 0.90, needsReview: false, zoneId: 'z1'),
        const ExtractedAnswer(questionNumber: 3, answer: 'C', confidence: 0.85, needsReview: false, zoneId: 'z1'),
      ]);
      final result = engine.grade(template: template, extraction: extraction);
      expect(result.totalScore, 3.0);
      expect(result.maxScore, 3.0);
      expect(result.percentage, 100.0);
      expect(result.letterGrade, 'A');
      expect(result.answers.where((a) => a.isCorrect).length, 3);
    });

    test('all wrong answers score 0%', () {
      final template = makeTemplate();
      final extraction = ExtractionResult(answers: [
        const ExtractedAnswer(questionNumber: 1, answer: 'D', confidence: 0.95, needsReview: false, zoneId: 'z1'),
        const ExtractedAnswer(questionNumber: 2, answer: 'D', confidence: 0.90, needsReview: false, zoneId: 'z1'),
        const ExtractedAnswer(questionNumber: 3, answer: 'D', confidence: 0.85, needsReview: false, zoneId: 'z1'),
      ]);
      final result = engine.grade(template: template, extraction: extraction);
      expect(result.totalScore, 0.0);
      expect(result.percentage, 0.0);
      expect(result.letterGrade, 'F');
    });

    test('case-insensitive matching works', () {
      final template = makeTemplate();
      final extraction = ExtractionResult(answers: [
        const ExtractedAnswer(questionNumber: 1, answer: 'a', confidence: 0.95, needsReview: false, zoneId: 'z1'),
        const ExtractedAnswer(questionNumber: 2, answer: 'b', confidence: 0.90, needsReview: false, zoneId: 'z1'),
        const ExtractedAnswer(questionNumber: 3, answer: 'c', confidence: 0.85, needsReview: false, zoneId: 'z1'),
      ]);
      final result = engine.grade(template: template, extraction: extraction);
      expect(result.totalScore, 3.0);
    });

    test('unreadable answers (low confidence, not reviewed) score 0', () {
      final template = makeTemplate();
      final extraction = ExtractionResult(answers: [
        const ExtractedAnswer(questionNumber: 1, answer: 'A', confidence: 0.95, needsReview: false, zoneId: 'z1'),
        const ExtractedAnswer(questionNumber: 2, answer: 'X', confidence: 0.3, needsReview: true, zoneId: 'z1'),
        const ExtractedAnswer(questionNumber: 3, answer: 'C', confidence: 0.85, needsReview: false, zoneId: 'z1'),
      ]);
      final result = engine.grade(template: template, extraction: extraction);
      expect(result.totalScore, 2.0);
      expect(result.answers[1].status, AnswerStatus.unreadable);
    });

    test('weighted scoring applies different points', () {
      final template = makeTemplate(
        questions: [
          const Question(id: 'q1', number: 1, type: QuestionType.mcq, correctAnswer: 'A', points: 2.0),
          const Question(id: 'q2', number: 2, type: QuestionType.mcq, correctAnswer: 'B', points: 3.0),
        ],
        scheme: GradingScheme.weighted,
      );
      final extraction = ExtractionResult(answers: [
        const ExtractedAnswer(questionNumber: 1, answer: 'A', confidence: 0.95, needsReview: false, zoneId: 'z1'),
        const ExtractedAnswer(questionNumber: 2, answer: 'D', confidence: 0.90, needsReview: false, zoneId: 'z1'),
      ]);
      final result = engine.grade(template: template, extraction: extraction);
      expect(result.totalScore, 2.0);
      expect(result.maxScore, 5.0);
      expect(result.percentage, 40.0);
    });

    test('letter grade thresholds are applied correctly', () {
      final template = makeTemplate(
        questions: List.generate(10, (i) => Question(
          id: 'q${i + 1}', number: i + 1, type: QuestionType.mcq, correctAnswer: 'A',
        )),
      );
      final extraction = ExtractionResult(
        answers: List.generate(10, (i) => ExtractedAnswer(
          questionNumber: i + 1, answer: i < 7 ? 'A' : 'X', confidence: 0.95, needsReview: false, zoneId: 'z1',
        )),
      );
      final result = engine.grade(template: template, extraction: extraction);
      expect(result.letterGrade, 'C');
    });

    test('missing answers for questions score as incorrect', () {
      final template = makeTemplate();
      final extraction = ExtractionResult(answers: [
        const ExtractedAnswer(questionNumber: 1, answer: 'A', confidence: 0.95, needsReview: false, zoneId: 'z1'),
        const ExtractedAnswer(questionNumber: 2, answer: 'B', confidence: 0.90, needsReview: false, zoneId: 'z1'),
      ]);
      final result = engine.grade(template: template, extraction: extraction);
      expect(result.answers.length, 3);
      expect(result.answers[2].status, AnswerStatus.incorrect);
      expect(result.answers[2].extractedAnswer, '');
    });

    test('short answer normalization works', () {
      final template = makeTemplate(questions: [
        const Question(id: 'q1', number: 1, type: QuestionType.shortAnswer, correctAnswer: 'New York'),
      ]);
      final extraction = ExtractionResult(answers: [
        const ExtractedAnswer(questionNumber: 1, answer: '  new   york  ', confidence: 0.95, needsReview: false, zoneId: 'z1'),
      ]);
      final result = engine.grade(template: template, extraction: extraction);
      expect(result.answers[0].isCorrect, true);
    });
  });
}
