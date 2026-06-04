# Scan-test-to-create-template Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Let a teacher photograph a printed math worksheet, send it to the StudentLens backend, and land in the existing `TemplateEditorScreen` pre-populated with the extracted questions and correct answers — turning a paper test into a saved `AssessmentTemplate` in one shot.

**Architecture:** Flutter app POSTs the captured image (multipart) to the local `http://localhost:8000/assessments/scan` endpoint (reached via `adb reverse tcp:8000 tcp:8000`). A pure mapper function converts the response JSON into an `AssessmentTemplate` shape (with a placeholder full-page zone so the existing student-grading pipeline still has something to read). A new `ScanTemplateScreen` drives camera capture → loading → success/error, then forwards an `AssessmentTemplate` to `TemplateEditorScreen` via a new optional constructor param.

**Tech Stack:** Flutter 3.35.3 · Dart 3.9.2 · Riverpod (`@riverpod` codegen) · Freezed · go_router · `http: ^1.2.0` (new) · existing StudentLens FastAPI backend at `~/Desktop/StudentLens`

**Spec:** `docs/superpowers/specs/2026-05-15-scan-test-to-create-template-design.md`

---

## Task 1: Add `expression` field to `Question` model

**Files:**
- Modify: `lib/features/assessment/models/assessment_template.dart`
- Test: `test/unit/models/assessment_template_test.dart` (existing — verify)

- [ ] **Step 1: Open the model and add the new field**

Edit `lib/features/assessment/models/assessment_template.dart`, find the `Question` Freezed class (around line 78), and add `String? expression`:

```dart
@freezed
class Question with _$Question {
  const factory Question({
    required String id,
    required int number,
    required QuestionType type,
    required String correctAnswer,
    @Default(1.0) double points,
    String? expression,
  }) = _Question;

  factory Question.fromJson(Map<String, dynamic> json) =>
      _$QuestionFromJson(json);
}
```

- [ ] **Step 2: Regenerate Freezed + json_serializable code**

Run: `/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs`

Expected: 19+ outputs written; `assessment_template.freezed.dart` and `assessment_template.g.dart` updated to include `expression`.

- [ ] **Step 3: Add a round-trip test**

Add to `test/unit/models/assessment_template_test.dart`:

```dart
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
});
```

- [ ] **Step 4: Run tests**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/models/assessment_template_test.dart`

Expected: PASS.

- [ ] **Step 5: Run analyzer**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze lib/features/assessment/models/`

Expected: No issues.

- [ ] **Step 6: Commit**

```bash
git add lib/features/assessment/models/assessment_template.dart \
        lib/features/assessment/models/assessment_template.freezed.dart \
        lib/features/assessment/models/assessment_template.g.dart \
        test/unit/models/assessment_template_test.dart
git commit -m "feat(model): add optional expression field to Question"
```

---

## Task 2: Add `http` package and `api_config.dart`

**Files:**
- Modify: `pubspec.yaml`
- Create: `lib/core/config/api_config.dart`

- [ ] **Step 1: Add `http` to pubspec.yaml**

In `pubspec.yaml`, under `dependencies:`, after `share_plus`, add:

```yaml
  http: ^1.2.0
```

- [ ] **Step 2: Install**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter pub get`

Expected: "Got dependencies!"

- [ ] **Step 3: Create the config file**

Create `lib/core/config/api_config.dart`:

```dart
/// Centralized API configuration.
///
/// `kStudentLensBaseUrl` points at `http://localhost:8000`. In dev, the
/// phone reaches this via `adb reverse tcp:8000 tcp:8000` — see README.
/// For production this constant will be replaced by a real base URL.
const String kStudentLensBaseUrl = 'http://localhost:8000';
```

- [ ] **Step 4: Run analyzer**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze lib/core/config/`

Expected: No issues.

- [ ] **Step 5: Commit**

```bash
git add pubspec.yaml pubspec.lock lib/core/config/api_config.dart
git commit -m "feat(config): add http dep and StudentLens base URL"
```

---

## Task 3: ScanFailure types

**Files:**
- Create: `lib/features/assessment/services/scan_failure.dart`
- Create: `test/unit/services/scan_failure_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/unit/services/scan_failure_test.dart`:

```dart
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
```

- [ ] **Step 2: Run test to verify it fails**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/services/scan_failure_test.dart`

Expected: FAIL — "Target of URI doesn't exist".

- [ ] **Step 3: Create the implementation**

Create `lib/features/assessment/services/scan_failure.dart`:

```dart
/// Errors that can surface from [AssessmentScanService.scanFromPhoto].
///
/// Each failure carries a [userMessage] suitable for a SnackBar — the UI
/// layer should never need to inspect the type, just display the message.
sealed class ScanFailure implements Exception {
  const ScanFailure();
  String get userMessage;
}

class BackendUnreachable extends ScanFailure {
  const BackendUnreachable();

  @override
  String get userMessage =>
      'Backend unreachable. Make sure `adb reverse tcp:8000 tcp:8000` is '
      'running and the backend is started, then try again.';
}

class ServerError extends ScanFailure {
  final int status;
  final String body;
  const ServerError({required this.status, required this.body});

  @override
  String get userMessage {
    final snippet = body.length > 200 ? '${body.substring(0, 200)}…' : body;
    return 'Server error ($status). $snippet';
  }
}

class NoQuestionsDetected extends ScanFailure {
  const NoQuestionsDetected();

  @override
  String get userMessage =>
      'No questions detected in the photo. Try a clearer, well-lit shot of '
      'the whole worksheet.';
}

class ParseError extends ScanFailure {
  final String reason;
  const ParseError({required this.reason});

  @override
  String get userMessage => "Couldn't read the backend response: $reason";
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/services/scan_failure_test.dart`

Expected: PASS, 5 tests.

- [ ] **Step 5: Commit**

```bash
git add lib/features/assessment/services/scan_failure.dart \
        test/unit/services/scan_failure_test.dart
git commit -m "feat(scan): add ScanFailure sealed hierarchy"
```

---

## Task 4: Pure response→template mapper

**Files:**
- Create: `lib/features/assessment/services/assessment_scan_mapper.dart`
- Create: `test/unit/services/assessment_scan_mapper_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/unit/services/assessment_scan_mapper_test.dart`:

```dart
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
      final json = {...canonical}..remove('skill');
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
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/services/assessment_scan_mapper_test.dart`

Expected: FAIL — "Target of URI doesn't exist".

- [ ] **Step 3: Implement the mapper**

Create `lib/features/assessment/services/assessment_scan_mapper.dart`:

```dart
import 'package:uuid/uuid.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/services/scan_failure.dart';

const _uuid = Uuid();

/// Convert the JSON returned by StudentLens `/assessments/scan` into an
/// [AssessmentTemplate]. Pure function — no I/O, no clock dependency
/// except `DateTime.now()` for the timestamps.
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
```

- [ ] **Step 4: Run test to verify it passes**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/services/assessment_scan_mapper_test.dart`

Expected: PASS, 8 tests.

- [ ] **Step 5: Commit**

```bash
git add lib/features/assessment/services/assessment_scan_mapper.dart \
        test/unit/services/assessment_scan_mapper_test.dart
git commit -m "feat(scan): pure StudentLens response → AssessmentTemplate mapper"
```

---

## Task 5: HTTP service

**Files:**
- Create: `lib/features/assessment/services/assessment_scan_service.dart`
- Create: `test/unit/services/assessment_scan_service_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/unit/services/assessment_scan_service_test.dart`:

```dart
import 'dart:async';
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
      // Multipart bodies always include the field name as ASCII bytes.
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
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/services/assessment_scan_service_test.dart`

Expected: FAIL — "Target of URI doesn't exist".

- [ ] **Step 3: Implement the service**

Create `lib/features/assessment/services/assessment_scan_service.dart`:

```dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:assessment_scanner/core/config/api_config.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/services/assessment_scan_mapper.dart';
import 'package:assessment_scanner/features/assessment/services/scan_failure.dart';

/// Wraps the StudentLens `/assessments/scan` endpoint. Pure mapping logic
/// lives in [mapScanResponse]; this class owns the multipart upload and
/// HTTP-error → [ScanFailure] classification.
class AssessmentScanService {
  AssessmentScanService({
    http.Client? client,
    String? baseUrl,
    Duration timeout = const Duration(seconds: 30),
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? kStudentLensBaseUrl,
        _timeout = timeout;

  final http.Client _client;
  final String _baseUrl;
  final Duration _timeout;

  Future<AssessmentTemplate> scanFromPhoto(Uint8List bytes) async {
    final uri = Uri.parse('$_baseUrl/assessments/scan');
    final request = http.MultipartRequest('POST', uri)
      ..files.add(http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: 'scan.png',
      ));

    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(_timeout);
      response = await http.Response.fromStream(streamed);
    } on SocketException {
      throw const BackendUnreachable();
    } on TimeoutException {
      throw const BackendUnreachable();
    } on http.ClientException {
      throw const BackendUnreachable();
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ServerError(status: response.statusCode, body: response.body);
    }

    final Map<String, dynamic> decoded;
    try {
      decoded = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw ParseError(reason: e.toString());
    }

    return mapScanResponse(decoded);
  }

  void close() => _client.close();
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/services/assessment_scan_service_test.dart`

Expected: PASS, 6 tests.

- [ ] **Step 5: Commit**

```bash
git add lib/features/assessment/services/assessment_scan_service.dart \
        test/unit/services/assessment_scan_service_test.dart
git commit -m "feat(scan): AssessmentScanService with multipart upload + error mapping"
```

---

## Task 6: Riverpod provider for the scan

**Files:**
- Create: `lib/features/assessment/providers/scan_provider.dart`
- Create: `test/unit/providers/scan_provider_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/unit/providers/scan_provider_test.dart`:

```dart
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/providers/scan_provider.dart';
import 'package:assessment_scanner/features/assessment/services/assessment_scan_service.dart';
import 'package:assessment_scanner/features/assessment/services/scan_failure.dart';

class _FakeService extends AssessmentScanService {
  _FakeService(this._impl) : super();
  final Future<AssessmentTemplate> Function(Uint8List) _impl;
  @override
  Future<AssessmentTemplate> scanFromPhoto(Uint8List bytes) => _impl(bytes);
}

AssessmentTemplate _template() => AssessmentTemplate(
      id: 't1',
      name: 'Practice',
      subject: 'Math',
      zones: const [],
      questions: const [],
      gradingScheme: GradingScheme.simple,
      gradeThresholds: const {'A': 90},
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

void main() {
  test('scan() transitions data(null) → loading → data(template)', () async {
    final container = ProviderContainer(overrides: [
      assessmentScanServiceProvider.overrideWithValue(
        _FakeService((_) async => _template()),
      ),
    ]);
    addTearDown(container.dispose);

    expect(container.read(templateScanProvider).value, isNull);
    final fut = container.read(templateScanProvider.notifier).scan(Uint8List(4));
    expect(container.read(templateScanProvider).isLoading, isTrue);
    await fut;
    expect(container.read(templateScanProvider).value?.name, 'Practice');
  });

  test('scan() with failing service exposes the ScanFailure on error', () async {
    final container = ProviderContainer(overrides: [
      assessmentScanServiceProvider.overrideWithValue(
        _FakeService((_) async => throw const NoQuestionsDetected()),
      ),
    ]);
    addTearDown(container.dispose);

    await container.read(templateScanProvider.notifier).scan(Uint8List(4));
    final state = container.read(templateScanProvider);
    expect(state.hasError, isTrue);
    expect(state.error, isA<NoQuestionsDetected>());
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/providers/scan_provider_test.dart`

Expected: FAIL — "Target of URI doesn't exist".

- [ ] **Step 3: Implement the provider**

Create `lib/features/assessment/providers/scan_provider.dart`:

```dart
import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/services/assessment_scan_service.dart';
import 'package:assessment_scanner/features/assessment/services/scan_failure.dart';

part 'scan_provider.g.dart';

@Riverpod(keepAlive: true)
AssessmentScanService assessmentScanService(Ref ref) {
  final service = AssessmentScanService();
  ref.onDispose(service.close);
  return service;
}

/// Drives the photo-to-template scan from camera UI. State transitions:
///   data(null)            initial
///   loading               after scan() called
///   data(template)        on success
///   error(ScanFailure)    on failure
///
/// `keepAlive: true` — the result is consumed on a later screen
/// (TemplateEditorScreen), same lifecycle reason as CapturedImage.
@Riverpod(keepAlive: true)
class TemplateScan extends _$TemplateScan {
  @override
  AsyncValue<AssessmentTemplate?> build() => const AsyncValue.data(null);

  Future<void> scan(Uint8List bytes) async {
    state = const AsyncValue.loading();
    try {
      final template =
          await ref.read(assessmentScanServiceProvider).scanFromPhoto(bytes);
      state = AsyncValue.data(template);
    } on ScanFailure catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void clear() => state = const AsyncValue.data(null);
}
```

- [ ] **Step 4: Regenerate Riverpod codegen**

Run: `/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs`

Expected: writes `scan_provider.g.dart`.

- [ ] **Step 5: Run test to verify it passes**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/providers/scan_provider_test.dart`

Expected: PASS, 2 tests.

- [ ] **Step 6: Commit**

```bash
git add lib/features/assessment/providers/scan_provider.dart \
        lib/features/assessment/providers/scan_provider.g.dart \
        test/unit/providers/scan_provider_test.dart
git commit -m "feat(scan): TemplateScan async notifier"
```

---

## Task 7: Pre-populate `TemplateEditorScreen` from constructor

**Files:**
- Modify: `lib/features/assessment/presentation/screens/template_editor_screen.dart`

- [ ] **Step 1: Read the file fully to confirm current shape**

Run: `cat "lib/features/assessment/presentation/screens/template_editor_screen.dart" | head -100`

Confirm the constructor signature is `const TemplateEditorScreen({super.key, this.templateId});` and `_loadTemplate()` only loads when `templateId != null`.

- [ ] **Step 2: Add an `initialTemplate` constructor param**

Edit `lib/features/assessment/presentation/screens/template_editor_screen.dart`. Change the class header and `initState`:

Replace:
```dart
class TemplateEditorScreen extends ConsumerStatefulWidget {
  final String? templateId;

  const TemplateEditorScreen({super.key, this.templateId});
```

With:
```dart
class TemplateEditorScreen extends ConsumerStatefulWidget {
  final String? templateId;

  /// Pre-populated template used when arriving from the scan flow.
  /// When set and [templateId] is null, the editor opens as if the user
  /// is creating a new template, but with all fields pre-filled.
  final AssessmentTemplate? initialTemplate;

  const TemplateEditorScreen({
    super.key,
    this.templateId,
    this.initialTemplate,
  });
```

Then update `_loadTemplate`:

Replace:
```dart
  Future<void> _loadTemplate() async {
    if (widget.templateId != null) {
      final template = await ref
          .read(assessmentNotifierProvider.notifier)
          .getById(widget.templateId!);
      if (template != null && mounted) {
        setState(() {
          _nameController.text = template.name;
          _subjectController.text = template.subject;
          _gradingScheme = template.gradingScheme;
          _zones = List.from(template.zones);
          _questions = List.from(template.questions);
        });
      }
    }
    if (mounted) setState(() => _loading = false);
  }
```

With:
```dart
  Future<void> _loadTemplate() async {
    AssessmentTemplate? template;
    if (widget.templateId != null) {
      template = await ref
          .read(assessmentNotifierProvider.notifier)
          .getById(widget.templateId!);
    } else if (widget.initialTemplate != null) {
      template = widget.initialTemplate;
    }
    if (template != null && mounted) {
      setState(() {
        _nameController.text = template!.name;
        _subjectController.text = template.subject;
        _gradingScheme = template.gradingScheme;
        _zones = List.from(template.zones);
        _questions = List.from(template.questions);
      });
    }
    if (mounted) setState(() => _loading = false);
  }
```

- [ ] **Step 3: Run analyzer**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze lib/features/assessment/presentation/screens/template_editor_screen.dart`

Expected: No issues.

- [ ] **Step 4: Run existing tests to confirm no regression**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/`

Expected: All tests still PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/assessment/presentation/screens/template_editor_screen.dart
git commit -m "feat(editor): accept optional initialTemplate to pre-populate fields"
```

---

## Task 8: Show `expression` in `QuestionEditorWidget`

**Files:**
- Modify: `lib/features/assessment/widgets/question_editor_widget.dart`

- [ ] **Step 1: Locate the question render block**

Run: `grep -n "ListTile\|Card\|Row" lib/features/assessment/widgets/question_editor_widget.dart | head -10`

Identify the widget that renders an individual question (likely a `ListTile` or `Card` with subtitle containing the correct answer).

- [ ] **Step 2: Add expression display**

In the per-question render block, locate the subtitle/secondary text widget and inject the expression directly above or below the correct answer field. Add a conditional block like:

```dart
if (question.expression != null && question.expression!.isNotEmpty)
  Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      question.expression!,
      style: TextStyle(
        fontSize: 12,
        color: Theme.of(context).colorScheme.outline,
        fontStyle: FontStyle.italic,
      ),
    ),
  ),
```

The exact placement depends on the existing layout — put it where the teacher can see it as visual context for the correct answer (e.g., right above the correctAnswer text field).

- [ ] **Step 3: Run analyzer**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze lib/features/assessment/widgets/`

Expected: No issues.

- [ ] **Step 4: Commit**

```bash
git add lib/features/assessment/widgets/question_editor_widget.dart
git commit -m "feat(editor): show question expression as visual context"
```

---

## Task 9: ScanTemplateScreen UI

**Files:**
- Create: `lib/features/assessment/presentation/screens/scan_template_screen.dart`

- [ ] **Step 1: Implement the screen**

Create `lib/features/assessment/presentation/screens/scan_template_screen.dart`:

```dart
import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:assessment_scanner/features/assessment/providers/scan_provider.dart';
import 'package:assessment_scanner/features/assessment/services/scan_failure.dart';

class ScanTemplateScreen extends ConsumerStatefulWidget {
  const ScanTemplateScreen({super.key});

  @override
  ConsumerState<ScanTemplateScreen> createState() => _ScanTemplateScreenState();
}

class _ScanTemplateScreenState extends ConsumerState<ScanTemplateScreen> {
  Future<void> _pickAndScan(ImageSource source) async {
    dev.log('[SCAN-T] _pickAndScan source=${source.name}', name: 'scan');
    final picker = ImagePicker();
    final XFile? xFile;
    try {
      xFile = await picker.pickImage(source: source, imageQuality: 90);
    } on PlatformException catch (e) {
      dev.log('[SCAN-T] PlatformException code=${e.code}', name: 'scan');
      if (!mounted) return;
      final isPermission = e.code == 'camera_access_denied' ||
          e.code == 'photo_access_denied';
      final msg = isPermission
          ? 'Permission denied. Enable camera/photos for Assessment Scanner in Settings.'
          : 'Could not open ${source.name}: ${e.message ?? e.code}';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }
    if (xFile == null) return;
    final bytes = await xFile.readAsBytes();
    dev.log('[SCAN-T] readAsBytes len=${bytes.length}', name: 'scan');

    await ref.read(templateScanProvider.notifier).scan(bytes);

    if (!mounted) return;
    final state = ref.read(templateScanProvider);
    if (state.hasError) {
      final failure = state.error;
      final text = failure is ScanFailure
          ? failure.userMessage
          : 'Unexpected error: $failure';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
      return;
    }
    final template = state.value;
    if (template == null) return;
    dev.log('[SCAN-T] scan ok, questions=${template.questions.length}', name: 'scan');

    // Hand the extracted template off to the editor and clear our state.
    context.push('/templates/scan/review', extra: template);
    ref.read(templateScanProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(templateScanProvider);
    final isLoading = state.isLoading;
    return Scaffold(
      appBar: AppBar(title: const Text('Scan a Test')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.document_scanner_outlined,
                size: 96,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'Photograph a printed test',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                "We'll read the questions and correct answers, then drop you "
                'into the template editor to review.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
              ),
              const SizedBox(height: 40),
              if (isLoading)
                Column(
                  children: const [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Extracting questions…'),
                  ],
                )
              else ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _pickAndScan(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('Take Photo'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _pickAndScan(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Choose from Gallery'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Run analyzer**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze lib/features/assessment/presentation/screens/scan_template_screen.dart`

Expected: No issues. (The `context.push('/templates/scan/review', ...)` won't resolve until Task 10 adds the route — but `flutter analyze` doesn't check route paths so the file compiles cleanly.)

- [ ] **Step 3: Commit**

```bash
git add lib/features/assessment/presentation/screens/scan_template_screen.dart
git commit -m "feat(scan): ScanTemplateScreen UI with camera + gallery"
```

---

## Task 10: Router routes

**Files:**
- Modify: `lib/core/router/app_router.dart`

- [ ] **Step 1: Add the two new routes**

In `lib/core/router/app_router.dart`, locate the `/templates` route block (around line 51). Find the existing `routes: [...]` nested list under it. Add two new routes inside that list, after the existing `:id` route:

```dart
GoRoute(
  path: 'scan',
  parentNavigatorKey: _rootNavigatorKey,
  builder: (context, state) => const ScanTemplateScreen(),
  routes: [
    GoRoute(
      path: 'review',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final template = state.extra as AssessmentTemplate;
        return TemplateEditorScreen(initialTemplate: template);
      },
    ),
  ],
),
```

- [ ] **Step 2: Add the missing imports**

At the top of `app_router.dart`, after the existing imports, add:

```dart
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/presentation/screens/scan_template_screen.dart';
```

- [ ] **Step 3: Run analyzer**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze lib/core/router/app_router.dart`

Expected: No issues.

- [ ] **Step 4: Commit**

```bash
git add lib/core/router/app_router.dart
git commit -m "feat(router): add /templates/scan and /templates/scan/review routes"
```

---

## Task 11: "Scan from photo" action on Templates list

**Files:**
- Modify: `lib/features/assessment/presentation/screens/template_list_screen.dart`

- [ ] **Step 1: Read the existing screen**

Run: `cat "lib/features/assessment/presentation/screens/template_list_screen.dart" | head -100`

Locate the existing action that creates a new blank template (likely a FloatingActionButton or AppBar action that navigates to `/templates/new`).

- [ ] **Step 2: Add a second action for "Scan from photo"**

Below or alongside the existing "New template" action, add a complementary entry. If the existing pattern uses an AppBar `actions:` list, append:

```dart
IconButton(
  tooltip: 'Scan from photo',
  icon: const Icon(Icons.document_scanner_outlined),
  onPressed: () => context.push('/templates/scan'),
),
```

If the pattern uses a FloatingActionButton, convert to a `Column` of two FABs (one for `New`, one for `Scan from photo`) or use `SpeedDial`-style stacking. Pick whichever matches the existing app's visual language.

- [ ] **Step 3: Run analyzer**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze lib/features/assessment/presentation/screens/template_list_screen.dart`

Expected: No issues.

- [ ] **Step 4: Commit**

```bash
git add lib/features/assessment/presentation/screens/template_list_screen.dart
git commit -m "feat(templates): add Scan-from-photo entry on template list"
```

---

## Task 12: Home screen rework — two cards

**Files:**
- Modify: `lib/features/camera/presentation/screens/home_screen.dart`

- [ ] **Step 1: Replace the single card with two cards**

In `lib/features/camera/presentation/screens/home_screen.dart`, locate the single "Scan Assessment / Start Scanning" card (around lines 18–58). Replace with two side-by-side or stacked cards.

Replace the block from `// Scan Card` through the matching closing `),` of that single Card widget with:

```dart
          // Scan a Test card — new flow
          Card(
            elevation: 4,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.push('/templates/scan'),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.document_scanner_outlined,
                      size: 64,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Scan a Test',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Photograph a printed test to automatically create a grading template.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => context.push('/templates/scan'),
                      icon: const Icon(Icons.photo_camera),
                      label: const Text('Scan Test'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Grade Student Work card — existing flow
          Card(
            elevation: 4,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.push('/scan'),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.grading_outlined,
                      size: 64,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Grade Student Work',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Photograph a student's filled answer sheet and grade it against an existing template.",
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => context.push('/scan'),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Grade'),
                    ),
                  ],
                ),
              ),
            ),
          ),
```

(The existing `const SizedBox(height: 24)` and the "Recent Results" block below stay unchanged.)

- [ ] **Step 2: Run analyzer**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze lib/features/camera/presentation/screens/home_screen.dart`

Expected: No issues.

- [ ] **Step 3: Commit**

```bash
git add lib/features/camera/presentation/screens/home_screen.dart
git commit -m "feat(home): split scan card into Scan-a-Test + Grade-Student-Work"
```

---

## Task 13: Update README with adb-reverse dev step

**Files:**
- Modify: `README.md` (create if missing)

- [ ] **Step 1: Check whether a README exists**

Run: `ls "/Users/markozrinjanin/Desktop/scan app/README.md" 2>&1`

If it does, append. If it doesn't, create with the content below.

- [ ] **Step 2: Append (or create with) the dev-setup section**

Add to the README under a `## Development` heading (create one if needed):

```markdown
### Scan-test-to-create-template flow

The "Scan a Test" home-screen action POSTs to the StudentLens backend at
`http://localhost:8000`. On a connected Android phone, route phone-local
traffic to the dev Mac via ADB reverse:

```bash
adb -s <device-id> reverse tcp:8000 tcp:8000
```

The backend must be running before you scan:

```bash
cd ~/Desktop/StudentLens
.venv/bin/python -m uvicorn app.main:app --reload
```
```

- [ ] **Step 3: Commit**

```bash
git add README.md
git commit -m "docs: README dev-setup for scan-test flow (adb reverse + backend)"
```

---

## Task 14: End-to-end verification on phone

**Files:** none (manual hardware test)

- [ ] **Step 1: Build the APK**

Run: `cd "/Users/markozrinjanin/Desktop/scan app" && /Users/markozrinjanin/development/flutter/bin/flutter build apk --debug`

Expected: `✓ Built build/app/outputs/flutter-apk/app-debug.apk`.

- [ ] **Step 2: Set up ADB reverse**

Run: `/Users/markozrinjanin/Library/Android/sdk/platform-tools/adb -s R5CX23M65FB reverse tcp:8000 tcp:8000`

Expected: prints `8000` (the chosen forwarded port).

- [ ] **Step 3: Ensure StudentLens backend is running**

In a separate terminal: `cd ~/Desktop/StudentLens && .venv/bin/python -m uvicorn app.main:app --reload`

Verify with: `curl http://localhost:8000/health` → `{"status":"ok"}`.

Then verify from the phone: `/Users/markozrinjanin/Library/Android/sdk/platform-tools/adb -s R5CX23M65FB shell curl -s http://localhost:8000/health` → same `{"status":"ok"}`.

- [ ] **Step 4: Install + launch on phone**

Run:
```bash
/Users/markozrinjanin/development/flutter/bin/flutter install -d R5CX23M65FB --debug
/Users/markozrinjanin/Library/Android/sdk/platform-tools/adb -s R5CX23M65FB shell am start -n com.assessmentscanner.assessment_scanner/.MainActivity
```

Expected: app launches, home screen shows TWO cards ("Scan a Test" and "Grade Student Work").

- [ ] **Step 5: Test the happy path on the user's existing test PDF**

On the phone:
1. Tap **Scan a Test** → camera/gallery screen appears
2. Tap **Choose from Gallery** (easier than re-photographing the existing PDF)
3. Pick `math_quiz_blank.pdf` (you may need to transfer it to the phone first, OR for testing photograph it on screen). Alternatively use the camera on a printed page.
4. Loading spinner shows "Extracting questions…"
5. After ~5–15s the template editor opens, name pre-filled (e.g. "Practice Check E" or skill string), and the question list shows extracted questions with `12 x 13` (etc.) as visual context

- [ ] **Step 6: Capture logcat during the test**

In a terminal during the test:
```bash
/Users/markozrinjanin/Library/Android/sdk/platform-tools/adb -s R5CX23M65FB logcat -T 0 2>&1 | grep -E "\[SCAN-T\]|\[CAP\]|\[PREVIEW\]|PlatformException|E/flutter"
```

You should see `[SCAN-T] _pickAndScan` → `[SCAN-T] readAsBytes` → `[SCAN-T] scan ok` sequence with no exceptions.

- [ ] **Step 7: Test the error paths**

1. Stop the backend (`Ctrl-C` the uvicorn). Try Scan a Test → should snackbar `Backend unreachable. Make sure adb reverse...`. Restart backend.
2. Pick an obviously non-test image (e.g. a selfie). Should snackbar `No questions detected...`.

- [ ] **Step 8: Run the full test suite one more time**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test`

Expected: all tests PASS.

- [ ] **Step 9: Final commit (if anything in build artifacts/lockfiles changed)**

```bash
git status
# If clean: nothing to commit. If there are stragglers, commit them.
```

---

## Notes for the implementing engineer

- **Codegen runs:** Tasks 1 and 6 both run `dart run build_runner build --delete-conflicting-outputs`. Don't forget — Riverpod and Freezed both depend on it. If `flutter test` complains about a missing `_$Foo` symbol, run it.
- **Test directories:** existing tests live under `test/unit/` and `test/widget/`. Mirror that. If `test/unit/services/` or `test/unit/providers/` directories don't exist yet, just create them.
- **`flutter run` quirk:** on this machine, `flutter run` loses TTY when invoked in a headless background shell, which kills hot reload. For verification (Task 14), prefer `flutter build apk` + `flutter install` + `am start` over `flutter run`. Use `adb logcat` to read `dev.log` output (the strings include `[SCAN-T]` markers so they grep cleanly).
- **Backend URL:** the spec recommends `adb reverse` for dev. The `kStudentLensBaseUrl` constant lives in `lib/core/config/api_config.dart` — change it there if the deployment story changes.
- **No DRY shortcuts:** every task that changes code includes the full code to write. Read each task fully before starting.
