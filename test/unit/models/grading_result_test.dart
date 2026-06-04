import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/features/grading/models/grading_result.dart';

void main() {
  group('GradingResult', () {
    test('serialization round-trip preserves all fields', () {
      final result = GradingResult(
        id: 'result-1',
        templateId: 'template-1',
        templateName: 'Math Quiz',
        studentName: 'John Doe',
        studentId: 'S001',
        extractedHeaderText: 'John Doe\nS001',
        answers: [
          const AnswerResult(
            questionNumber: 1,
            extractedAnswer: 'A',
            correctAnswer: 'A',
            isCorrect: true,
            confidence: 0.95,
            status: AnswerStatus.correct,
          ),
          const AnswerResult(
            questionNumber: 2,
            extractedAnswer: 'B',
            correctAnswer: 'C',
            isCorrect: false,
            confidence: 0.88,
            status: AnswerStatus.incorrect,
          ),
        ],
        totalScore: 1.0,
        maxScore: 2.0,
        percentage: 50.0,
        letterGrade: 'F',
        scannedAt: DateTime(2026, 4, 1),
      );

      final json = jsonEncode(result.toJson());
      final decoded = GradingResult.fromJson(jsonDecode(json));
      expect(decoded, equals(result));
    });

    test('AnswerStatus enum values are correct', () {
      expect(AnswerStatus.values.length, 3);
      expect(AnswerStatus.values, contains(AnswerStatus.correct));
      expect(AnswerStatus.values, contains(AnswerStatus.incorrect));
      expect(AnswerStatus.values, contains(AnswerStatus.unreadable));
    });
  });
}
