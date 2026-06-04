import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/services/assessment_scan_mapper.dart';
import 'package:assessment_scanner/features/assessment/services/scan_failure.dart';

void main() {
  group('mapScanResponse', () {
    final canonical = {
      'test_id': 'S1.M.PC.E.4',
      'standard': '4.NBT.B.5a',
      'skill': 'Multiply two-digit by two-digit',
      'title': 'Practice Check E',
      'directions': 'Solve each problem.',
      'questions': [
        {'number': 1, 'expression': '12 x 13', 'correct_answer': 156},
        {'number': 2, 'expression': '11 x 11', 'correct_answer': 121},
      ],
    };

    test('happy path produces a usable AssessmentTemplate', () {
      final t = mapScanResponse(canonical);
      expect(t.name, 'Practice Check E');
      expect(t.subject, 'Multiply two-digit by two-digit');
      expect(t.questions, hasLength(2));
      expect(t.questions[0].number, 1);
      expect(t.questions[0].correctAnswer, '156');
      expect(t.questions[0].expression, '12 x 13');
      expect(t.questions[0].type, QuestionType.shortAnswer);
      expect(t.questions[0].points, 1.0);
      expect(t.questions[0].id, isNotEmpty);
      expect(t.gradingScheme, GradingScheme.simple);
    });

    test('title null falls back to skill for the name', () {
      final json = {...canonical, 'title': null};
      final t = mapScanResponse(json);
      expect(t.name, 'Multiply two-digit by two-digit');
    });

    test('integer correct_answer stringifies without trailing .0', () {
      final t = mapScanResponse(canonical);
      expect(t.questions[0].correctAnswer, '156');
      expect(t.questions[0].correctAnswer, isNot(contains('.')));
    });

    test('non-integer correct_answer keeps its decimals', () {
      final json = {
        ...canonical,
        'questions': [
          {'number': 1, 'expression': '5 / 2', 'correct_answer': 2.5},
        ],
      };
      final t = mapScanResponse(json);
      expect(t.questions[0].correctAnswer, '2.5');
    });

    test('skill missing falls back to "Math"', () {
      final json = Map<String, dynamic>.from(canonical);
      json.remove('skill');
      json['title'] = null;
      final t = mapScanResponse(json);
      expect(t.subject, 'Math');
      expect(t.name, 'Math'); // both fell back
    });

    test('empty questions throws NoQuestionsDetected', () {
      final json = {...canonical, 'questions': <Map<String, dynamic>>[]};
      expect(() => mapScanResponse(json), throwsA(isA<NoQuestionsDetected>()));
    });

    test('generates one placeholder zone covering 1..N', () {
      final t = mapScanResponse(canonical);
      expect(t.zones, hasLength(1));
      final z = t.zones.single;
      expect(z.type, ZoneType.shortAnswer);
      expect(z.rect.left, 0);
      expect(z.rect.top, 0);
      expect(z.rect.width, 1);
      expect(z.rect.height, 1);
      expect(z.questionRange?.start, 1);
      expect(z.questionRange?.end, 2);
    });

    test('every Question gets a unique id', () {
      final t = mapScanResponse(canonical);
      final ids = t.questions.map((q) => q.id).toSet();
      expect(ids.length, t.questions.length);
    });

    test('v2 backend response (extra bank_id and created fields) maps cleanly', () {
      final v2Response = <String, dynamic>{
        'bank_id': 42,
        'created': true,
        'test_id': 'S1.M.PC.E.4',
        'standard': '4.NBT.B.5a',
        'skill': 'Multiply',
        'title': 'Practice E',
        'questions': [
          {'number': 1, 'expression': '12 x 13', 'correct_answer': 156},
        ],
      };
      final t = mapScanResponse(v2Response);
      expect(t.name, 'Practice E');
      expect(t.questions, hasLength(1));
      expect(t.questions[0].expression, '12 x 13');
    });

    test('mapper persists test_id and bank_id from response', () {
      final v2Response = {
        'bank_id': 42,
        'created': true,
        'test_id': 'S1.M.PC.E.1',
        'standard': '4.NBT.A.1',
        'skill': 'Place value',
        'title': 'PV Quiz',
        'questions': [
          {'number': 1, 'expression': '10 x 10', 'correct_answer': 100},
        ],
      };
      final t = mapScanResponse(v2Response);
      expect(t.testId, 'S1.M.PC.E.1');
      expect(t.bankId, 42);
    });
  });
}
