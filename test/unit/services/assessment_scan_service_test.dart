import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:assessment_scanner/features/assessment/services/assessment_scan_service.dart';
import 'package:assessment_scanner/features/assessment/services/scan_failure.dart';

void main() {
  group('AssessmentScanService.scanFromPhoto', () {
    final pretendBytes = Uint8List.fromList([1, 2, 3, 4]);
    final happyBody = jsonEncode({
      'test_id': 'S1.M.PC.E.4',
      'standard': null,
      'skill': 'Multiply',
      'title': 'Practice E',
      'directions': null,
      'questions': [
        {'number': 1, 'expression': '12 x 13', 'correct_answer': 156},
      ],
    });

    test('200 response → AssessmentTemplate', () async {
      final client = MockClient((req) async {
        expect(req.method, 'POST');
        expect(req.url.path, '/assessments/scan');
        expect(req.headers['content-type'], startsWith('multipart/form-data'));
        return http.Response(happyBody, 200);
      });
      final service = AssessmentScanService(
        client: client,
        baseUrl: 'http://localhost:8000',
      );
      final t = await service.scanFromPhoto(pretendBytes);
      expect(t.name, 'Practice E');
      expect(t.questions, hasLength(1));
    });

    test('multipart body includes a "file" field with the bytes', () async {
      Uint8List? receivedBody;
      final client = MockClient((req) async {
        receivedBody = req.bodyBytes;
        return http.Response(happyBody, 200);
      });
      final service = AssessmentScanService(
        client: client,
        baseUrl: 'http://localhost:8000',
      );
      await service.scanFromPhoto(pretendBytes);
      expect(utf8.decode(receivedBody!, allowMalformed: true), contains('name="file"'));
    });

    test('500 status → ServerError', () async {
      final client = MockClient((req) async => http.Response('boom', 500));
      final service = AssessmentScanService(
        client: client,
        baseUrl: 'http://localhost:8000',
      );
      await expectLater(
        service.scanFromPhoto(pretendBytes),
        throwsA(isA<ServerError>()),
      );
    });

    test('SocketException → BackendUnreachable', () async {
      final client = MockClient((req) async {
        throw const SocketException('connection refused');
      });
      final service = AssessmentScanService(
        client: client,
        baseUrl: 'http://localhost:8000',
      );
      await expectLater(
        service.scanFromPhoto(pretendBytes),
        throwsA(isA<BackendUnreachable>()),
      );
    });

    test('malformed JSON → ParseError', () async {
      final client = MockClient((req) async => http.Response('not json', 200));
      final service = AssessmentScanService(
        client: client,
        baseUrl: 'http://localhost:8000',
      );
      await expectLater(
        service.scanFromPhoto(pretendBytes),
        throwsA(isA<ParseError>()),
      );
    });

    test('empty questions array bubbles up NoQuestionsDetected', () async {
      final body = jsonEncode({
        'skill': 'Math',
        'questions': [],
      });
      final client = MockClient((req) async => http.Response(body, 200));
      final service = AssessmentScanService(
        client: client,
        baseUrl: 'http://localhost:8000',
      );
      await expectLater(
        service.scanFromPhoto(pretendBytes),
        throwsA(isA<NoQuestionsDetected>()),
      );
    });

    test('TimeoutException → BackendUnreachable', () async {
      final client = MockClient((req) async {
        await Future<void>.delayed(const Duration(seconds: 10));
        return http.Response(happyBody, 200);
      });
      final service = AssessmentScanService(
        client: client,
        baseUrl: 'http://localhost:8000',
        timeout: const Duration(milliseconds: 50),
      );
      await expectLater(
        service.scanFromPhoto(pretendBytes),
        throwsA(isA<BackendUnreachable>()),
      );
    });

    test('top-level JSON array body → ParseError', () async {
      final client = MockClient((req) async => http.Response('[{"oops": true}]', 200));
      final service = AssessmentScanService(
        client: client,
        baseUrl: 'http://localhost:8000',
      );
      await expectLater(
        service.scanFromPhoto(pretendBytes),
        throwsA(isA<ParseError>()),
      );
    });
  });
}
