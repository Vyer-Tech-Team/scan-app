import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/core/utils/string_utils.dart';

void main() {
  group('StringUtils.normalizeAnswer', () {
    test('trims whitespace', () {
      expect(StringUtils.normalizeAnswer('  hello  '), 'hello');
    });
    test('collapses internal whitespace to single spaces', () {
      expect(StringUtils.normalizeAnswer('hello   world'), 'hello world');
    });
    test('lowercases', () {
      expect(StringUtils.normalizeAnswer('HELLO'), 'hello');
    });
    test('strips leading and trailing punctuation', () {
      expect(StringUtils.normalizeAnswer('.hello.'), 'hello');
      expect(StringUtils.normalizeAnswer(',answer,'), 'answer');
    });
    test('preserves internal punctuation', () {
      expect(StringUtils.normalizeAnswer("it's fine"), "it's fine");
    });
    test('handles empty string', () {
      expect(StringUtils.normalizeAnswer(''), '');
    });
    test('normalizes tab and newline to space', () {
      expect(StringUtils.normalizeAnswer('hello\tworld\nfoo'), 'hello world foo');
    });
  });
  group('StringUtils.matchAnswers', () {
    test('exact MCQ match case-insensitive', () {
      expect(StringUtils.matchAnswers('a', 'A'), true);
    });
    test('MCQ mismatch', () {
      expect(StringUtils.matchAnswers('a', 'B'), false);
    });
    test('short answer with extra whitespace matches', () {
      expect(StringUtils.matchAnswers('New  York', 'new york'), true);
    });
    test('short answer with trailing punctuation matches', () {
      expect(StringUtils.matchAnswers('answer.', 'answer'), true);
    });
  });
}
