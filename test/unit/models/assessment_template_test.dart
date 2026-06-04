import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';

void main() {
  group('AssessmentTemplate', () {
    test('serialization round-trip preserves all fields', () {
      final template = AssessmentTemplate(
        id: 'test-id',
        name: 'Math Quiz 1',
        subject: 'Math',
        zones: [
          TemplateZone(
            id: 'zone-1',
            type: ZoneType.header,
            label: 'Student Info',
            rect: const ZoneRect(left: 0.0, top: 0.0, width: 1.0, height: 0.15),
            headerConfig: const HeaderConfig(nameLineIndex: 0, idLineIndex: 1),
          ),
          TemplateZone(
            id: 'zone-2',
            type: ZoneType.mcq,
            label: 'Answers',
            rect: const ZoneRect(left: 0.0, top: 0.15, width: 1.0, height: 0.85),
            questionRange: const QuestionRange(start: 1, end: 10),
          ),
        ],
        questions: [
          const Question(
            id: 'q-1',
            number: 1,
            type: QuestionType.mcq,
            correctAnswer: 'A',
            points: 1.0,
          ),
        ],
        gradingScheme: GradingScheme.simple,
        gradeThresholds: {'A': 90, 'B': 80, 'C': 70, 'D': 60, 'F': 0},
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );

      final json = jsonEncode(template.toJson());
      final decoded = AssessmentTemplate.fromJson(jsonDecode(json));
      expect(decoded, equals(template));
    });

    test('ZoneRect values are between 0.0 and 1.0', () {
      const rect = ZoneRect(left: 0.0, top: 0.0, width: 1.0, height: 0.15);
      expect(rect.left, greaterThanOrEqualTo(0.0));
      expect(rect.left, lessThanOrEqualTo(1.0));
      expect(rect.width, greaterThanOrEqualTo(0.0));
      expect(rect.width, lessThanOrEqualTo(1.0));
    });

    test('QuestionRange contains expected range', () {
      const range = QuestionRange(start: 1, end: 20);
      expect(range.start, 1);
      expect(range.end, 20);
    });

    test('AssessmentTemplate persists testId and bankId through JSON', () {
      final template = AssessmentTemplate(
        id: 't1',
        name: 'Practice',
        subject: 'Math',
        zones: const [],
        questions: const [],
        gradingScheme: GradingScheme.simple,
        gradeThresholds: const {'A': 90},
        createdAt: DateTime.parse('2026-01-01'),
        updatedAt: DateTime.parse('2026-01-01'),
        testId: 'S1.M.PC.E.1',
        bankId: 42,
      );
      final encoded = template.toJson();
      expect(encoded['testId'], 'S1.M.PC.E.1');
      expect(encoded['bankId'], 42);
      final decoded = AssessmentTemplate.fromJson(encoded);
      expect(decoded.testId, 'S1.M.PC.E.1');
      expect(decoded.bankId, 42);
    });

    test('AssessmentTemplate omits testId/bankId from JSON when null', () {
      final template = AssessmentTemplate(
        id: 't1',
        name: 'Practice',
        subject: 'Math',
        zones: const [],
        questions: const [],
        gradingScheme: GradingScheme.simple,
        gradeThresholds: const {'A': 90},
        createdAt: DateTime.parse('2026-01-01'),
        updatedAt: DateTime.parse('2026-01-01'),
      );
      final encoded = template.toJson();
      expect(encoded.containsKey('testId'), isFalse);
      expect(encoded.containsKey('bankId'), isFalse);
      final decoded = AssessmentTemplate.fromJson(encoded);
      expect(decoded.testId, isNull);
      expect(decoded.bankId, isNull);
    });
  });

  group('Question', () {
    test('Question with expression round-trips through JSON', () {
      const q = Question(
        id: 'q1',
        number: 1,
        type: QuestionType.shortAnswer,
        correctAnswer: '156',
        expression: '12 x 13',
      );
      final encoded = q.toJson();
      expect(encoded['expression'], '12 x 13');
      final decoded = Question.fromJson(encoded);
      expect(decoded.expression, '12 x 13');

      // Verify that a Question WITHOUT expression serializes to JSON
      // that DOES NOT include the expression key
      const qNone = Question(
        id: 'q2',
        number: 2,
        type: QuestionType.shortAnswer,
        correctAnswer: '7',
      );
      final encodedNone = qNone.toJson();
      expect(encodedNone.containsKey('expression'), isFalse,
          reason: '@JsonKey(includeIfNull: false) should omit expression when null');
    });

    test('Question without expression still parses (back-compat)', () {
      final decoded = Question.fromJson({
        'id': 'q1',
        'number': 1,
        'type': 'shortAnswer',
        'correctAnswer': '156',
        'points': 1.0,
      });
      expect(decoded.expression, isNull);
      expect(decoded.id, 'q1');
      expect(decoded.number, 1);
      expect(decoded.correctAnswer, '156');
      expect(decoded.type, QuestionType.shortAnswer);
    });
  });
}
