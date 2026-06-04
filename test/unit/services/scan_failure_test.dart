import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/features/assessment/services/scan_failure.dart';

void main() {
  group('ScanFailure', () {
    test('BackendUnreachable has actionable user message', () {
      const e = BackendUnreachable();
      expect(e.userMessage, contains('Backend unreachable'));
      expect(e.userMessage, contains('adb reverse'));
    });

    test('ServerError includes status code in message', () {
      const e = ServerError(status: 500, body: 'boom');
      expect(e.userMessage, contains('500'));
      expect(e.userMessage, contains('boom'));
    });

    test('ServerError truncates very long bodies', () {
      final e = ServerError(status: 502, body: 'x' * 500);
      expect(e.userMessage.length, lessThan(300));
    });

    test('NoQuestionsDetected has clear retry guidance', () {
      const e = NoQuestionsDetected();
      expect(e.userMessage, contains('No questions detected'));
      expect(e.userMessage, contains('clearer'));
    });

    test('ParseError surfaces the reason', () {
      const e = ParseError(reason: 'bad json');
      expect(e.userMessage, contains('bad json'));
    });
  });
}
