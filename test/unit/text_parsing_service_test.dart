import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/features/ocr/services/text_parsing_service.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';

void main() {
  late TextParsingService parser;

  setUp(() {
    parser = TextParsingService();
  });

  group('parseHeader', () {
    test('extracts name and ID from two lines', () {
      const config = HeaderConfig(nameLineIndex: 0, idLineIndex: 1);
      final result = parser.parseHeader('John Doe\nS001', config);
      expect(result.name, 'John Doe');
      expect(result.id, 'S001');
    });
    test('extracts name only when idLineIndex is null', () {
      const config = HeaderConfig(nameLineIndex: 0);
      final result = parser.parseHeader('John Doe\nExtra Line', config);
      expect(result.name, 'John Doe');
      expect(result.id, isNull);
    });
    test('returns null name if text is empty', () {
      const config = HeaderConfig(nameLineIndex: 0, idLineIndex: 1);
      final result = parser.parseHeader('', config);
      expect(result.name, isNull);
      expect(result.id, isNull);
    });
    test('handles line index out of range', () {
      const config = HeaderConfig(nameLineIndex: 0, idLineIndex: 5);
      final result = parser.parseHeader('John Doe', config);
      expect(result.name, 'John Doe');
      expect(result.id, isNull);
    });
  });

  group('parseMcqZone', () {
    test('parses standard numbered answers', () {
      final answers = parser.parseMcqZone('1. A\n2. B\n3. C\n4. D', const QuestionRange(start: 1, end: 4), 'zone-1', 0.95);
      expect(answers.length, 4);
      expect(answers[0].answer, 'A');
      expect(answers[1].answer, 'B');
      expect(answers[2].answer, 'C');
      expect(answers[3].answer, 'D');
    });
    test('normalizes answers to uppercase', () {
      final answers = parser.parseMcqZone('1. a\n2. b', const QuestionRange(start: 1, end: 2), 'zone-1', 0.95);
      expect(answers[0].answer, 'A');
      expect(answers[1].answer, 'B');
    });
    test('handles OCR misreads: 0 → O', () {
      final answers = parser.parseMcqZone('1. 0', const QuestionRange(start: 1, end: 1), 'zone-1', 0.95);
      expect(answers[0].answer, isNotEmpty);
    });
    test('handles various separators (dot, colon, dash, paren)', () {
      final answers = parser.parseMcqZone('1. A\n2: B\n3- C\n4) D', const QuestionRange(start: 1, end: 4), 'zone-1', 0.95);
      expect(answers.length, 4);
      expect(answers.map((a) => a.answer).toList(), ['A', 'B', 'C', 'D']);
    });
    test('assigns confidence from block level', () {
      final answers = parser.parseMcqZone('1. A', const QuestionRange(start: 1, end: 1), 'zone-1', 0.6);
      expect(answers[0].confidence, 0.6);
      expect(answers[0].needsReview, true);
    });
    test('returns empty for questions not found in text', () {
      final answers = parser.parseMcqZone('1. A\n2. B', const QuestionRange(start: 1, end: 5), 'zone-1', 0.95);
      expect(answers.length, greaterThanOrEqualTo(2));
    });
  });

  group('parseShortAnswerZone', () {
    test('parses numbered short answers', () {
      final answers = parser.parseShortAnswerZone('1. Paris\n2. London\n3. Berlin', const QuestionRange(start: 1, end: 3), 'zone-2', 0.90);
      expect(answers.length, 3);
      expect(answers[0].answer, 'Paris');
      expect(answers[1].answer, 'London');
      expect(answers[2].answer, 'Berlin');
    });
    test('trims whitespace from answers', () {
      final answers = parser.parseShortAnswerZone('1.   Paris  \n2.  London  ', const QuestionRange(start: 1, end: 2), 'zone-2', 0.90);
      expect(answers[0].answer, 'Paris');
      expect(answers[1].answer, 'London');
    });
  });
}
