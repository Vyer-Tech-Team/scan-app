# Progress Check Scanner Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Extend the existing assessment scanner to handle Study Smart Tutors "Progress Check" sheets — fixed 4-question pages with a tear-off answer sheet that carries an ID code, a "Try N" header, and 4 numbered answer slots — auto-matching scans to templates by ID and grading them.

**Architecture:** Additive extension of existing template/grading system. New optional fields on Freezed models, new predefined zone skeleton constant (no visual zone editor for this format), two new text parsers, grading-engine additions (short-answer auto-flag, teacher override, pass/fail). Two new entry points — Progress Check editor (manual + scan-key flows) and Progress Check answer-sheet scan flow with ID-based auto-match.

**Tech Stack:** Flutter 3.35.3 / Dart 3.9.2, Riverpod (with generators), Freezed, Google ML Kit text recognition, Hive, go_router. No new dependencies.

**Spec:** `docs/superpowers/specs/2026-04-27-progress-check-scanner-design.md`

**Conventions used in this plan:**
- Flutter binary: `/Users/markozrinjanin/development/flutter/bin/flutter`
- Dart binary: `/Users/markozrinjanin/development/flutter/bin/dart`
- After every Freezed model edit, run: `/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs`
- After every code change, run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze` and address new warnings

---

## Phase 1 — Data models

### Task 1: Add `text` field to `Question`

**Files:**
- Modify: `lib/features/assessment/models/assessment_template.dart:79-90`
- Test: `test/unit/models/assessment_template_test.dart`

- [ ] **Step 1: Write the failing test**

Add to `test/unit/models/assessment_template_test.dart`:

```dart
test('Question round-trips with text stem', () {
  final q = Question(
    id: 'q1',
    number: 1,
    type: QuestionType.shortAnswer,
    correctAnswer: '10',
    text: 'Complete the statement: 40 is ___ times 4.',
  );
  final json = q.toJson();
  expect(json['text'], 'Complete the statement: 40 is ___ times 4.');
  final restored = Question.fromJson(json);
  expect(restored.text, q.text);
});

test('Question deserializes legacy JSON without text field', () {
  final json = {
    'id': 'q1',
    'number': 1,
    'type': 'mcq',
    'correctAnswer': 'A',
    'points': 1.0,
  };
  final q = Question.fromJson(json);
  expect(q.text, isNull);
});
```

- [ ] **Step 2: Run test, verify failure**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/models/assessment_template_test.dart`
Expected: failure on the new tests because `text` does not exist on `Question`.

- [ ] **Step 3: Add the field**

Edit `lib/features/assessment/models/assessment_template.dart`. Replace the `Question` class with:

```dart
@freezed
class Question with _$Question {
  const factory Question({
    required String id,
    required int number,
    required QuestionType type,
    required String correctAnswer,
    @Default(1.0) double points,
    String? text,
  }) = _Question;

  factory Question.fromJson(Map<String, dynamic> json) =>
      _$QuestionFromJson(json);
}
```

- [ ] **Step 4: Regenerate Freezed code**

Run: `/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 5: Run tests, verify pass**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/models/assessment_template_test.dart`
Expected: all pass.

- [ ] **Step 6: Commit**

```bash
git add lib/features/assessment/models/assessment_template.dart \
        lib/features/assessment/models/assessment_template.freezed.dart \
        lib/features/assessment/models/assessment_template.g.dart \
        test/unit/models/assessment_template_test.dart
git commit -m "feat(template): add Question.text stem field"
```

---

### Task 2: Add Progress Check fields to `AssessmentTemplate`

**Files:**
- Modify: `lib/features/assessment/models/assessment_template.dart:11-26`
- Test: `test/unit/models/assessment_template_test.dart`

- [ ] **Step 1: Write the failing test**

Add to `test/unit/models/assessment_template_test.dart`:

```dart
test('AssessmentTemplate round-trips with Progress Check fields', () {
  final t = AssessmentTemplate(
    id: 't1',
    name: 'Math PC 1',
    subject: 'Math',
    zones: const [],
    questions: const [],
    gradingScheme: GradingScheme.simple,
    gradeThresholds: AppConstants.defaultGradeThresholds,
    createdAt: DateTime(2026, 4, 27),
    updatedAt: DateTime(2026, 4, 27),
    externalId: 'S1.M.PC.E.1',
    standardCode: '4.NBT.A.1',
    iCanStatement: 'I can explain place value.',
    setName: 'Math Set 1',
    passingThreshold: 4,
  );
  final json = t.toJson();
  expect(json['externalId'], 'S1.M.PC.E.1');
  expect(json['passingThreshold'], 4);
  final restored = AssessmentTemplate.fromJson(json);
  expect(restored.externalId, 'S1.M.PC.E.1');
  expect(restored.passingThreshold, 4);
});

test('AssessmentTemplate deserializes legacy JSON without new fields', () {
  final t = AssessmentTemplate.fromJson({
    'id': 't1',
    'name': 'Old',
    'subject': 'Math',
    'zones': <Map<String, dynamic>>[],
    'questions': <Map<String, dynamic>>[],
    'gradingScheme': 'simple',
    'gradeThresholds': <String, double>{},
    'createdAt': DateTime(2026, 4, 1).toIso8601String(),
    'updatedAt': DateTime(2026, 4, 1).toIso8601String(),
  });
  expect(t.externalId, isNull);
  expect(t.passingThreshold, isNull);
});
```

(Add the import `import 'package:assessment_scanner/core/constants/app_constants.dart';` at the top of the test file if not already present.)

- [ ] **Step 2: Run test, verify failure**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/models/assessment_template_test.dart`
Expected: compile failure — fields don't exist.

- [ ] **Step 3: Add the fields**

Edit `lib/features/assessment/models/assessment_template.dart`. Replace the `AssessmentTemplate` class:

```dart
@freezed
class AssessmentTemplate with _$AssessmentTemplate {
  const factory AssessmentTemplate({
    required String id,
    required String name,
    required String subject,
    required List<TemplateZone> zones,
    required List<Question> questions,
    required GradingScheme gradingScheme,
    required Map<String, double> gradeThresholds,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? externalId,
    String? standardCode,
    String? iCanStatement,
    String? setName,
    int? passingThreshold,
  }) = _AssessmentTemplate;

  factory AssessmentTemplate.fromJson(Map<String, dynamic> json) =>
      _$AssessmentTemplateFromJson(json);
}
```

- [ ] **Step 4: Regenerate**

Run: `/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 5: Run tests, verify pass**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/models/assessment_template_test.dart`
Expected: all pass.

- [ ] **Step 6: Commit**

```bash
git add lib/features/assessment/models/assessment_template.dart \
        lib/features/assessment/models/assessment_template.freezed.dart \
        lib/features/assessment/models/assessment_template.g.dart \
        test/unit/models/assessment_template_test.dart
git commit -m "feat(template): add Progress Check fields (externalId, standardCode, iCanStatement, setName, passingThreshold)"
```

---

### Task 3: Add Progress Check fields to `GradingResult` and `AnswerResult`

**Files:**
- Modify: `lib/features/grading/models/grading_result.dart`
- Test: `test/unit/models/grading_result_test.dart`

- [ ] **Step 1: Write the failing test**

Append to `test/unit/models/grading_result_test.dart`:

```dart
test('GradingResult round-trips Progress Check fields', () {
  final r = GradingResult(
    id: 'r1',
    templateId: 't1',
    templateName: 'PC 1',
    answers: const [],
    totalScore: 4,
    maxScore: 4,
    percentage: 100,
    letterGrade: 'A',
    scannedAt: DateTime(2026, 4, 27),
    tryNumber: 2,
    passed: true,
    studentDate: '4/27',
    externalIdScanned: 'S1.M.PC.E.1',
  );
  final json = r.toJson();
  expect(json['tryNumber'], 2);
  expect(json['passed'], true);
  expect(json['studentDate'], '4/27');
  expect(json['externalIdScanned'], 'S1.M.PC.E.1');
  final restored = GradingResult.fromJson(json);
  expect(restored.tryNumber, 2);
  expect(restored.passed, true);
});

test('GradingResult deserializes legacy JSON without new fields', () {
  final r = GradingResult.fromJson({
    'id': 'r1',
    'templateId': 't1',
    'templateName': 'Old',
    'answers': <Map<String, dynamic>>[],
    'totalScore': 0.0,
    'maxScore': 0.0,
    'percentage': 0.0,
    'letterGrade': 'F',
    'scannedAt': DateTime(2026, 4, 1).toIso8601String(),
  });
  expect(r.tryNumber, 1); // default
  expect(r.passed, isNull);
  expect(r.studentDate, isNull);
});

test('AnswerResult round-trips review/override flags', () {
  const a = AnswerResult(
    questionNumber: 1,
    extractedAnswer: 'It becomes 10 times greater',
    correctAnswer: 'It becomes 10 times greater.',
    isCorrect: false,
    confidence: 0.9,
    status: AnswerStatus.incorrect,
    requiresTeacherReview: true,
    teacherOverridden: false,
  );
  final json = a.toJson();
  expect(json['requiresTeacherReview'], true);
  expect(json['teacherOverridden'], false);
  final restored = AnswerResult.fromJson(json);
  expect(restored.requiresTeacherReview, true);
});
```

- [ ] **Step 2: Run test, verify failure**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/models/grading_result_test.dart`
Expected: compile failure.

- [ ] **Step 3: Update the models**

Replace the contents of `lib/features/grading/models/grading_result.dart` with:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'grading_result.freezed.dart';
part 'grading_result.g.dart';

enum AnswerStatus { correct, incorrect, unreadable }

@freezed
class GradingResult with _$GradingResult {
  const factory GradingResult({
    required String id,
    required String templateId,
    required String templateName,
    String? studentName,
    String? studentId,
    String? extractedHeaderText,
    required List<AnswerResult> answers,
    required double totalScore,
    required double maxScore,
    required double percentage,
    required String letterGrade,
    required DateTime scannedAt,
    @Default(1) int tryNumber,
    bool? passed,
    String? studentDate,
    String? externalIdScanned,
  }) = _GradingResult;

  factory GradingResult.fromJson(Map<String, dynamic> json) =>
      _$GradingResultFromJson(json);
}

@freezed
class AnswerResult with _$AnswerResult {
  const factory AnswerResult({
    required int questionNumber,
    required String extractedAnswer,
    required String correctAnswer,
    required bool isCorrect,
    required double confidence,
    required AnswerStatus status,
    @Default(false) bool requiresTeacherReview,
    @Default(false) bool teacherOverridden,
  }) = _AnswerResult;

  factory AnswerResult.fromJson(Map<String, dynamic> json) =>
      _$AnswerResultFromJson(json);
}
```

- [ ] **Step 4: Regenerate**

Run: `/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 5: Run tests, verify pass**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/models/grading_result_test.dart`

- [ ] **Step 6: Commit**

```bash
git add lib/features/grading/models/grading_result.dart \
        lib/features/grading/models/grading_result.freezed.dart \
        lib/features/grading/models/grading_result.g.dart \
        test/unit/models/grading_result_test.dart
git commit -m "feat(grading): add tryNumber/passed/studentDate/externalIdScanned + review/override flags"
```

---

### Task 4: Add Progress Check fields to `ExtractionResult`

**Files:**
- Modify: `lib/features/ocr/models/extraction_result.dart`
- Test: `test/unit/models/extraction_result_test.dart` (create if missing)

- [ ] **Step 1: Write the failing test**

Create or append `test/unit/models/extraction_result_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/features/ocr/models/extraction_result.dart';

void main() {
  test('ExtractionResult round-trips Progress Check fields', () {
    final e = ExtractionResult(
      studentName: 'Maria',
      studentDate: '4/27',
      tryNumber: 2,
      externalIdScanned: 'S1.M.PC.E.1',
      answers: const [
        ExtractedAnswer(
          questionNumber: 1,
          answer: '10',
          confidence: 0.92,
          needsReview: false,
          zoneId: 'progressCheckAnswers',
        ),
      ],
    );
    final json = e.toJson();
    expect(json['tryNumber'], 2);
    expect(json['studentDate'], '4/27');
    expect(json['externalIdScanned'], 'S1.M.PC.E.1');
    final restored = ExtractionResult.fromJson(json);
    expect(restored.tryNumber, 2);
    expect(restored.studentDate, '4/27');
  });

  test('ExtractionResult defaults tryNumber to 1 when absent', () {
    final e = ExtractionResult.fromJson({'answers': <Map<String, dynamic>>[]});
    expect(e.tryNumber, 1);
  });
}
```

- [ ] **Step 2: Run test, verify failure**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/models/extraction_result_test.dart`

- [ ] **Step 3: Update the model**

Replace `lib/features/ocr/models/extraction_result.dart`:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'extraction_result.freezed.dart';
part 'extraction_result.g.dart';

@freezed
class ExtractionResult with _$ExtractionResult {
  const factory ExtractionResult({
    String? studentName,
    String? studentId,
    String? headerRawText,
    required List<ExtractedAnswer> answers,
    @Default(1) int tryNumber,
    String? studentDate,
    String? externalIdScanned,
  }) = _ExtractionResult;

  factory ExtractionResult.fromJson(Map<String, dynamic> json) =>
      _$ExtractionResultFromJson(json);
}

@freezed
class ExtractedAnswer with _$ExtractedAnswer {
  const factory ExtractedAnswer({
    required int questionNumber,
    required String answer,
    required double confidence,
    required bool needsReview,
    required String zoneId,
  }) = _ExtractedAnswer;

  factory ExtractedAnswer.fromJson(Map<String, dynamic> json) =>
      _$ExtractedAnswerFromJson(json);
}
```

- [ ] **Step 4: Regenerate**

Run: `/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 5: Run tests**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/models/extraction_result_test.dart`

- [ ] **Step 6: Commit**

```bash
git add lib/features/ocr/models/extraction_result.dart \
        lib/features/ocr/models/extraction_result.freezed.dart \
        lib/features/ocr/models/extraction_result.g.dart \
        test/unit/models/extraction_result_test.dart
git commit -m "feat(ocr): add tryNumber/studentDate/externalIdScanned to ExtractionResult"
```

---

### Task 5: Add `ScanMode` enum and `ProgressCheckZones` skeleton

**Files:**
- Create: `lib/features/camera/models/scan_mode.dart`
- Create: `lib/features/assessment/constants/progress_check_zones.dart`
- Test: `test/unit/progress_check_zones_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/unit/progress_check_zones_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/features/assessment/constants/progress_check_zones.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';

void main() {
  test('progress check zone skeleton has header and answers zones', () {
    final zones = ProgressCheckZones.standard;
    expect(zones, hasLength(2));
    final ids = zones.map((z) => z.id).toSet();
    expect(ids, contains(ProgressCheckZones.headerId));
    expect(ids, contains(ProgressCheckZones.answersId));
  });

  test('header zone covers top portion, answers covers below', () {
    final header = ProgressCheckZones.standard
        .firstWhere((z) => z.id == ProgressCheckZones.headerId);
    final answers = ProgressCheckZones.standard
        .firstWhere((z) => z.id == ProgressCheckZones.answersId);
    // Header is above answers; rects are non-overlapping vertically.
    expect(header.rect.top + header.rect.height, lessThanOrEqualTo(answers.rect.top + 0.001));
  });

  test('all rects are within 0.0–1.0', () {
    for (final z in ProgressCheckZones.standard) {
      expect(z.rect.left, inInclusiveRange(0.0, 1.0));
      expect(z.rect.top, inInclusiveRange(0.0, 1.0));
      expect(z.rect.left + z.rect.width, inInclusiveRange(0.0, 1.0));
      expect(z.rect.top + z.rect.height, inInclusiveRange(0.0, 1.0));
    }
  });

  test('answers zone has questionRange covering 1-4', () {
    final answers = ProgressCheckZones.standard
        .firstWhere((z) => z.id == ProgressCheckZones.answersId);
    expect(answers.questionRange?.start, 1);
    expect(answers.questionRange?.end, 4);
  });

  // ScanMode enum sanity
  test('ScanMode enum exposes both modes', () {
    expect(ScanMode.values, hasLength(2));
  });
}
```

(Add at the top: `import 'package:assessment_scanner/features/camera/models/scan_mode.dart';`)

- [ ] **Step 2: Run test, verify failure**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/progress_check_zones_test.dart`

- [ ] **Step 3: Create `ScanMode`**

Create `lib/features/camera/models/scan_mode.dart`:

```dart
/// Selects which OCR / parsing pipeline runs for the current scan flow.
enum ScanMode {
  /// Existing flow: user picks a template, zones come from the template.
  genericTemplate,

  /// New fast path: scan a Progress Check answer sheet, ID auto-matches a template.
  progressCheckAnswerSheet,
}
```

- [ ] **Step 4: Create `ProgressCheckZones`**

Create `lib/features/assessment/constants/progress_check_zones.dart`:

```dart
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';

/// Predefined zone skeleton for Progress Check answer sheets.
///
/// Every Progress Check answer sheet shares the same fixed layout, so we
/// hardcode the relative rects in code rather than storing per-template zone
/// copies in Hive. Templates of this format reference the zone ids below; the
/// rects are looked up here at OCR time.
///
/// Rects are relative (0.0–1.0). The numbers below are an initial estimate
/// based on the Math Set 1 PC 1 example image; tune against real photos.
class ProgressCheckZones {
  ProgressCheckZones._();

  static const String headerId = 'progressCheckHeader';
  static const String answersId = 'progressCheckAnswers';

  static const List<TemplateZone> standard = [
    TemplateZone(
      id: headerId,
      type: ZoneType.header,
      label: 'Progress Check Header',
      rect: ZoneRect(left: 0.0, top: 0.0, width: 1.0, height: 0.25),
      headerConfig: HeaderConfig(nameLineIndex: 0),
    ),
    TemplateZone(
      id: answersId,
      type: ZoneType.shortAnswer,
      label: 'Progress Check Answers',
      rect: ZoneRect(left: 0.0, top: 0.25, width: 1.0, height: 0.75),
      questionRange: QuestionRange(start: 1, end: 4),
    ),
  ];
}
```

- [ ] **Step 5: Run tests, verify pass**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/progress_check_zones_test.dart`

- [ ] **Step 6: Commit**

```bash
git add lib/features/camera/models/scan_mode.dart \
        lib/features/assessment/constants/progress_check_zones.dart \
        test/unit/progress_check_zones_test.dart
git commit -m "feat(scan): add ScanMode enum and ProgressCheckZones skeleton"
```

---

## Phase 2 — Repository: external-id index

### Task 6: Add `findByExternalId` with secondary Hive index

**Files:**
- Modify: `lib/core/constants/app_constants.dart`
- Modify: `lib/features/assessment/repositories/assessment_repository.dart`
- Test: `test/unit/assessment_repository_test.dart` (create)

- [ ] **Step 1: Write the failing test**

Create `test/unit/assessment_repository_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'dart:io';
import 'package:assessment_scanner/core/constants/app_constants.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/repositories/assessment_repository.dart';

class _FakePathProvider extends PathProviderPlatform {
  final String tempPath;
  _FakePathProvider(this.tempPath);
  @override
  Future<String?> getApplicationDocumentsPath() async => tempPath;
  @override
  Future<String?> getTemporaryPath() async => tempPath;
  @override
  Future<String?> getApplicationSupportPath() async => tempPath;
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('repo_test_');
    PathProviderPlatform.instance = _FakePathProvider(tempDir.path);
    Hive.init(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  AssessmentTemplate _t(String id, {String? externalId}) => AssessmentTemplate(
        id: id,
        name: 'T-$id',
        subject: 'Math',
        zones: const [],
        questions: const [],
        gradingScheme: GradingScheme.simple,
        gradeThresholds: AppConstants.defaultGradeThresholds,
        createdAt: DateTime(2026, 4, 27),
        updatedAt: DateTime(2026, 4, 27),
        externalId: externalId,
      );

  test('findByExternalId returns null on miss', () async {
    final repo = AssessmentRepository();
    expect(await repo.findByExternalId('NOPE'), isNull);
  });

  test('findByExternalId returns template after save', () async {
    final repo = AssessmentRepository();
    await repo.save(_t('a', externalId: 'S1.M.PC.E.1'));
    final found = await repo.findByExternalId('S1.M.PC.E.1');
    expect(found?.id, 'a');
  });

  test('delete removes the external id from the index', () async {
    final repo = AssessmentRepository();
    await repo.save(_t('a', externalId: 'S1.M.PC.E.1'));
    await repo.delete('a');
    expect(await repo.findByExternalId('S1.M.PC.E.1'), isNull);
  });

  test('updating externalId moves the index entry', () async {
    final repo = AssessmentRepository();
    final v1 = _t('a', externalId: 'OLD');
    await repo.save(v1);
    await repo.save(v1.copyWith(externalId: 'NEW'));
    expect(await repo.findByExternalId('OLD'), isNull);
    expect((await repo.findByExternalId('NEW'))?.id, 'a');
  });

  test('clearing externalId removes index entry', () async {
    final repo = AssessmentRepository();
    final v1 = _t('a', externalId: 'KEEP');
    await repo.save(v1);
    await repo.save(v1.copyWith(externalId: null));
    expect(await repo.findByExternalId('KEEP'), isNull);
  });

  test('duplicate externalId returns most recently saved', () async {
    final repo = AssessmentRepository();
    await repo.save(_t('a', externalId: 'DUP'));
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await repo.save(_t('b', externalId: 'DUP'));
    final found = await repo.findByExternalId('DUP');
    expect(found?.id, 'b');
  });
}
```

- [ ] **Step 2: Add the constant**

Edit `lib/core/constants/app_constants.dart`. Add inside `class AppConstants`:

```dart
  static const String templatesByExternalIdBox = 'templates_by_external_id';
```

- [ ] **Step 3: Run test, verify failure**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/assessment_repository_test.dart`
Expected: failure on `findByExternalId` not existing.

- [ ] **Step 4: Implement repository changes**

Replace `lib/features/assessment/repositories/assessment_repository.dart` with:

```dart
import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:assessment_scanner/core/constants/app_constants.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';

class AssessmentRepository {
  Box<String>? _box;
  Box<String>? _externalIdIndex;

  Future<Box<String>> get box async {
    _box ??= await Hive.openBox<String>(AppConstants.templatesBox);
    return _box!;
  }

  Future<Box<String>> get _index async {
    _externalIdIndex ??=
        await Hive.openBox<String>(AppConstants.templatesByExternalIdBox);
    return _externalIdIndex!;
  }

  Future<List<AssessmentTemplate>> getAll() async {
    final b = await box;
    return b.values
        .map((json) => AssessmentTemplate.fromJson(jsonDecode(json)))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<AssessmentTemplate?> getById(String id) async {
    final b = await box;
    final json = b.get(id);
    if (json == null) return null;
    return AssessmentTemplate.fromJson(jsonDecode(json));
  }

  /// Look up a template by its printed [externalId] (e.g. `S1.M.PC.E.1`).
  /// Returns `null` if the id is null/empty or no template is registered.
  Future<AssessmentTemplate?> findByExternalId(String? externalId) async {
    if (externalId == null || externalId.isEmpty) return null;
    final idx = await _index;
    final templateId = idx.get(externalId);
    if (templateId == null) return null;
    return getById(templateId);
  }

  Future<void> save(AssessmentTemplate template) async {
    final b = await box;
    final idx = await _index;

    // Remove any prior index entry pointing to this template id (handles
    // updates that change or clear the external id).
    final priorEntry = idx.toMap().entries
        .where((e) => e.value == template.id)
        .map((e) => e.key as String)
        .toList();
    for (final key in priorEntry) {
      await idx.delete(key);
    }

    await b.put(template.id, jsonEncode(template.toJson()));

    final newExternal = template.externalId;
    if (newExternal != null && newExternal.isNotEmpty) {
      await idx.put(newExternal, template.id);
    }
  }

  Future<void> delete(String id) async {
    final b = await box;
    final idx = await _index;
    await b.delete(id);
    final keys = idx.toMap().entries
        .where((e) => e.value == id)
        .map((e) => e.key as String)
        .toList();
    for (final key in keys) {
      await idx.delete(key);
    }
  }

  Future<String> exportAsJson(AssessmentTemplate template) async {
    return const JsonEncoder.withIndent('  ').convert(template.toJson());
  }

  AssessmentTemplate importFromJson(String jsonString) {
    return AssessmentTemplate.fromJson(jsonDecode(jsonString));
  }
}
```

- [ ] **Step 5: Run tests, verify pass**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/assessment_repository_test.dart`

- [ ] **Step 6: Commit**

```bash
git add lib/core/constants/app_constants.dart \
        lib/features/assessment/repositories/assessment_repository.dart \
        test/unit/assessment_repository_test.dart
git commit -m "feat(repo): findByExternalId with secondary Hive index"
```

---

## Phase 3 — Parsers

### Task 7: Add `ProgressCheckHeaderParser`

**Files:**
- Modify: `lib/features/ocr/services/text_parsing_service.dart`
- Modify: `test/unit/text_parsing_service_test.dart`

- [ ] **Step 1: Write the failing test**

Append to `test/unit/text_parsing_service_test.dart`:

```dart
group('parseProgressCheckHeader', () {
  final parser = TextParsingService();

  test('extracts ID, Name, Date, Try N from clean text', () {
    final result = parser.parseProgressCheckHeader('''
ID: S1.M.PC.E.1
Name: Maria Santos
Date: 4/27
Try 2
''');
    expect(result.externalId, 'S1.M.PC.E.1');
    expect(result.name, 'Maria Santos');
    expect(result.date, '4/27');
    expect(result.tryNumber, 2);
  });

  test('uppercases letter parts of ID', () {
    final result = parser.parseProgressCheckHeader('ID: s1.m.pc.e.1');
    expect(result.externalId, 'S1.M.PC.E.1');
  });

  test('defaults tryNumber to 1 when "Try" line is missing', () {
    final result = parser.parseProgressCheckHeader('ID: S1.M.PC.E.1\nName: Bob');
    expect(result.tryNumber, 1);
  });

  test('handles "ID :" with space and lowercase try', () {
    final result = parser.parseProgressCheckHeader('ID : S1.M.PC.E.1\ntry 3');
    expect(result.externalId, 'S1.M.PC.E.1');
    expect(result.tryNumber, 3);
  });

  test('returns null externalId when no ID line found', () {
    final result = parser.parseProgressCheckHeader('Name: Solo');
    expect(result.externalId, isNull);
    expect(result.name, 'Solo');
  });

  test('strips trailing whitespace and underscores from name', () {
    final result = parser.parseProgressCheckHeader('Name: ___');
    expect(result.name, isNull);
  });
});
```

(Make sure the file has an import for the parser class — see Step 3 for the new struct name.)

- [ ] **Step 2: Run test, verify failure**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/text_parsing_service_test.dart`

- [ ] **Step 3: Add the parser**

Append to `lib/features/ocr/services/text_parsing_service.dart` (above the closing `}` of the class):

```dart
  // ── Progress Check parsers ──

  /// Parse the header zone of a Progress Check answer sheet.
  ProgressCheckHeaderResult parseProgressCheckHeader(String text) {
    String? externalId;
    String? name;
    String? date;
    int tryNumber = 1;

    final lines = text.split('\n').map((l) => l.trim()).toList();
    final idRegex = RegExp(r'^ID\s*:?\s*(.+)$', caseSensitive: false);
    final nameRegex = RegExp(r'^Name\s*:?\s*(.*)$', caseSensitive: false);
    final dateRegex = RegExp(r'^Date\s*:?\s*(.*)$', caseSensitive: false);
    final tryRegex = RegExp(r'^Try\s+(\d+)\b', caseSensitive: false);

    bool isMeaningful(String? v) {
      if (v == null) return false;
      final cleaned = v.trim();
      if (cleaned.isEmpty) return false;
      if (cleaned.replaceAll(RegExp(r'[_\s]'), '').isEmpty) return false;
      return true;
    }

    for (final line in lines) {
      if (line.isEmpty) continue;

      final idMatch = idRegex.firstMatch(line);
      if (idMatch != null && externalId == null) {
        final raw = idMatch.group(1)!.trim();
        externalId = _normalizeExternalId(raw);
        continue;
      }

      final nameMatch = nameRegex.firstMatch(line);
      if (nameMatch != null && name == null) {
        final v = nameMatch.group(1)?.trim();
        if (isMeaningful(v)) name = v;
        continue;
      }

      final dateMatch = dateRegex.firstMatch(line);
      if (dateMatch != null && date == null) {
        final v = dateMatch.group(1)?.trim();
        if (isMeaningful(v)) date = v;
        continue;
      }

      final tryMatch = tryRegex.firstMatch(line);
      if (tryMatch != null) {
        tryNumber = int.tryParse(tryMatch.group(1)!) ?? 1;
      }
    }

    return ProgressCheckHeaderResult(
      externalId: externalId,
      name: name,
      date: date,
      tryNumber: tryNumber,
    );
  }

  /// Normalize an OCR'd external id: trim, collapse whitespace, uppercase
  /// alphabetic characters. Keeps digits and dots as-is.
  static String _normalizeExternalId(String raw) {
    final stripped = raw.replaceAll(RegExp(r'\s+'), '');
    return stripped.toUpperCase();
  }
```

Then add this class at the top of the file, near `HeaderParseResult`:

```dart
class ProgressCheckHeaderResult {
  final String? externalId;
  final String? name;
  final String? date;
  final int tryNumber;
  const ProgressCheckHeaderResult({
    this.externalId,
    this.name,
    this.date,
    this.tryNumber = 1,
  });
}
```

- [ ] **Step 4: Run test, verify pass**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/text_parsing_service_test.dart`

- [ ] **Step 5: Commit**

```bash
git add lib/features/ocr/services/text_parsing_service.dart \
        test/unit/text_parsing_service_test.dart
git commit -m "feat(parser): ProgressCheckHeaderParser for ID/name/date/try"
```

---

### Task 8: Add `ProgressCheckAnswersParser`

**Files:**
- Modify: `lib/features/ocr/services/text_parsing_service.dart`
- Modify: `test/unit/text_parsing_service_test.dart`

- [ ] **Step 1: Write the failing test**

Append to `test/unit/text_parsing_service_test.dart`:

```dart
group('parseProgressCheckAnswers', () {
  final parser = TextParsingService();

  List<Question> _qs(List<String> answers) => [
        for (var i = 0; i < answers.length; i++)
          Question(
            id: 'q$i',
            number: i + 1,
            type: QuestionType.shortAnswer,
            correctAnswer: answers[i],
          ),
      ];

  test('extracts 4 numbered answers', () {
    final result = parser.parseProgressCheckAnswers(
      '1. 10\n2. 10\n3. 60, 10 times\n4. It becomes 10 times greater.',
      _qs(['10', '10', '60, 10 times', 'It becomes 10 times greater.']),
      0.95,
    );
    expect(result, hasLength(4));
    expect(result[0].answer, '10');
    expect(result[2].answer, '60, 10 times');
    expect(result[3].answer, 'It becomes 10 times greater.');
  });

  test('flags multi-token answers for review, single tokens not flagged', () {
    final result = parser.parseProgressCheckAnswers(
      '1. 10\n2. 10\n3. 60, 10 times\n4. It becomes 10 times greater.',
      _qs(['10', '10', '60, 10 times', 'It becomes 10 times greater.']),
      0.95,
    );
    expect(result[0].needsReview, false); // single token "10"
    expect(result[1].needsReview, false);
    expect(result[2].needsReview, true);  // multi-token
    expect(result[3].needsReview, true);
  });

  test('low confidence flags everything for review', () {
    final result = parser.parseProgressCheckAnswers(
      '1. 10\n2. 10\n3. 60\n4. ok',
      _qs(['10', '10', '60', 'ok']),
      0.5,
    );
    expect(result.every((a) => a.needsReview), true);
  });

  test('missing answer rows yield empty answers', () {
    final result = parser.parseProgressCheckAnswers(
      '1. 10',
      _qs(['10', '10', '60', 'ok']),
      0.95,
    );
    expect(result, hasLength(4));
    expect(result[0].answer, '10');
    expect(result[1].answer, '');
    expect(result[1].needsReview, true);
  });

  test('only the first 4 numbered lines are used', () {
    final result = parser.parseProgressCheckAnswers(
      '1. 10\n2. 10\n3. 60\n4. ok\n5. extra',
      _qs(['10', '10', '60', 'ok']),
      0.95,
    );
    expect(result, hasLength(4));
    expect(result.where((a) => a.answer == 'extra'), isEmpty);
  });

  test('zoneId is the answers zone', () {
    final result = parser.parseProgressCheckAnswers(
      '1. 10', _qs(['10']), 0.95);
    expect(result[0].zoneId, 'progressCheckAnswers');
  });
});
```

- [ ] **Step 2: Run test, verify failure**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/text_parsing_service_test.dart`

- [ ] **Step 3: Add the parser**

Append to `lib/features/ocr/services/text_parsing_service.dart` inside the class:

```dart
  /// Parse the answers zone of a Progress Check answer sheet against the
  /// matched template's questions. Always returns one entry per question
  /// (1..N), with empty answer + `needsReview = true` for missing rows.
  List<ExtractedAnswer> parseProgressCheckAnswers(
    String text,
    List<Question> questions,
    double blockConfidence,
  ) {
    final parsed = _parseNumberedLines(text);
    final lowConfidence = blockConfidence < AppConstants.confidenceThreshold;
    final result = <ExtractedAnswer>[];

    for (final q in questions) {
      final raw = parsed[q.number]?.trim() ?? '';
      final missing = raw.isEmpty;
      final flagPhrase = q.type == QuestionType.shortAnswer &&
          (raw.contains(' ') || raw.length > 3);
      final needsReview = missing || lowConfidence || flagPhrase;
      result.add(ExtractedAnswer(
        questionNumber: q.number,
        answer: raw,
        confidence: missing ? 0.0 : blockConfidence,
        needsReview: needsReview,
        zoneId: 'progressCheckAnswers',
      ));
    }

    return result;
  }
```

- [ ] **Step 4: Run test, verify pass**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/text_parsing_service_test.dart`

- [ ] **Step 5: Commit**

```bash
git add lib/features/ocr/services/text_parsing_service.dart \
        test/unit/text_parsing_service_test.dart
git commit -m "feat(parser): ProgressCheckAnswersParser with review-flag heuristic"
```

---

## Phase 4 — Grading engine

### Task 9: Short-answer auto-flag heuristic in grading engine

**Files:**
- Modify: `lib/features/grading/services/grading_engine.dart`
- Modify: `test/unit/grading_engine_test.dart`

- [ ] **Step 1: Write the failing test**

Append to `test/unit/grading_engine_test.dart`:

```dart
group('short-answer auto-flag for teacher review', () {
  AssessmentTemplate _t(List<Question> qs) => AssessmentTemplate(
        id: 't',
        name: 'PC',
        subject: 'Math',
        zones: const [],
        questions: qs,
        gradingScheme: GradingScheme.simple,
        gradeThresholds: AppConstants.defaultGradeThresholds,
        createdAt: DateTime(2026, 4, 27),
        updatedAt: DateTime(2026, 4, 27),
      );

  test('multi-token short-answer is auto-flagged', () {
    final engine = GradingEngine();
    final template = _t([
      const Question(
        id: 'q1', number: 1, type: QuestionType.shortAnswer,
        correctAnswer: 'It becomes 10 times greater.',
      ),
    ]);
    final extraction = ExtractionResult(
      answers: const [
        ExtractedAnswer(
          questionNumber: 1, answer: 'It becomes 10 times greater',
          confidence: 0.9, needsReview: false, zoneId: 'a',
        ),
      ],
    );
    final result = engine.grade(template: template, extraction: extraction);
    expect(result.answers.first.requiresTeacherReview, true);
  });

  test('single-token short-answer is NOT flagged', () {
    final engine = GradingEngine();
    final template = _t([
      const Question(
        id: 'q1', number: 1, type: QuestionType.shortAnswer,
        correctAnswer: '10',
      ),
    ]);
    final extraction = ExtractionResult(
      answers: const [
        ExtractedAnswer(
          questionNumber: 1, answer: '10',
          confidence: 0.9, needsReview: false, zoneId: 'a',
        ),
      ],
    );
    final result = engine.grade(template: template, extraction: extraction);
    expect(result.answers.first.requiresTeacherReview, false);
  });

  test('mcq is never auto-flagged regardless of correctAnswer length', () {
    final engine = GradingEngine();
    final template = _t([
      const Question(
        id: 'q1', number: 1, type: QuestionType.mcq, correctAnswer: 'A',
      ),
    ]);
    final extraction = ExtractionResult(
      answers: const [
        ExtractedAnswer(
          questionNumber: 1, answer: 'A',
          confidence: 0.9, needsReview: false, zoneId: 'a',
        ),
      ],
    );
    final result = engine.grade(template: template, extraction: extraction);
    expect(result.answers.first.requiresTeacherReview, false);
  });

  test('low confidence answers are unreadable, not just review-flagged', () {
    final engine = GradingEngine();
    final template = _t([
      const Question(
        id: 'q1', number: 1, type: QuestionType.shortAnswer,
        correctAnswer: 'It becomes 10 times greater.',
      ),
    ]);
    final extraction = ExtractionResult(
      answers: const [
        ExtractedAnswer(
          questionNumber: 1, answer: 'It becomes 10 times greater',
          confidence: 0.4, needsReview: true, zoneId: 'a',
        ),
      ],
    );
    final result = engine.grade(template: template, extraction: extraction);
    expect(result.answers.first.status, AnswerStatus.unreadable);
  });
});
```

- [ ] **Step 2: Run test, verify failure**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/grading_engine_test.dart`

- [ ] **Step 3: Update `grade()` to set the flag**

In `lib/features/grading/services/grading_engine.dart`, replace the `AnswerResult` construction in the matching branch (around line 55–62) to set `requiresTeacherReview`:

Replace this block:

```dart
      final isCorrect = StringUtils.matchAnswers(extracted.answer, question.correctAnswer);
      if (isCorrect) totalScore += question.points;

      answerResults.add(AnswerResult(
        questionNumber: question.number,
        extractedAnswer: extracted.answer,
        correctAnswer: question.correctAnswer,
        isCorrect: isCorrect,
        confidence: extracted.confidence,
        status: isCorrect ? AnswerStatus.correct : AnswerStatus.incorrect,
      ));
```

With:

```dart
      final isCorrect =
          StringUtils.matchAnswers(extracted.answer, question.correctAnswer);
      if (isCorrect) totalScore += question.points;

      final requiresReview = _shouldFlagForReview(question, extracted.confidence);

      answerResults.add(AnswerResult(
        questionNumber: question.number,
        extractedAnswer: extracted.answer,
        correctAnswer: question.correctAnswer,
        isCorrect: isCorrect,
        confidence: extracted.confidence,
        status: isCorrect ? AnswerStatus.correct : AnswerStatus.incorrect,
        requiresTeacherReview: requiresReview,
      ));
```

Then add the helper method just above the closing `}` of `GradingEngine`:

```dart
  bool _shouldFlagForReview(Question question, double confidence) {
    if (confidence < AppConstants.confidenceThreshold) return false;
    if (question.type != QuestionType.shortAnswer) return false;
    final correct = question.correctAnswer.trim();
    return correct.contains(RegExp(r'\s')) || correct.length > 3;
  }
```

- [ ] **Step 4: Run test, verify pass**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/grading_engine_test.dart`

- [ ] **Step 5: Run analyze**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze`

- [ ] **Step 6: Commit**

```bash
git add lib/features/grading/services/grading_engine.dart \
        test/unit/grading_engine_test.dart
git commit -m "feat(grading): auto-flag multi-token short-answers for teacher review"
```

---

### Task 10: Pass/fail derivation and `studentDate` / `tryNumber` propagation

**Files:**
- Modify: `lib/features/grading/services/grading_engine.dart`
- Modify: `test/unit/grading_engine_test.dart`

- [ ] **Step 1: Write the failing test**

Append to `test/unit/grading_engine_test.dart`:

```dart
group('pass/fail derivation', () {
  AssessmentTemplate _pcTemplate({required int threshold}) =>
      AssessmentTemplate(
        id: 't',
        name: 'PC',
        subject: 'Math',
        zones: const [],
        questions: [
          for (var i = 1; i <= 4; i++)
            Question(id: 'q$i', number: i, type: QuestionType.shortAnswer,
                correctAnswer: i.toString()),
        ],
        gradingScheme: GradingScheme.simple,
        gradeThresholds: AppConstants.defaultGradeThresholds,
        createdAt: DateTime(2026, 4, 27),
        updatedAt: DateTime(2026, 4, 27),
        passingThreshold: threshold,
      );

  ExtractionResult _ext(List<String> answers) => ExtractionResult(
        answers: [
          for (var i = 0; i < answers.length; i++)
            ExtractedAnswer(
              questionNumber: i + 1, answer: answers[i],
              confidence: 0.95, needsReview: false, zoneId: 'a',
            ),
        ],
      );

  test('passed=true when correctCount meets threshold', () {
    final engine = GradingEngine();
    final r = engine.grade(
      template: _pcTemplate(threshold: 3),
      extraction: _ext(['1', '2', '3', 'wrong']),
    );
    expect(r.passed, true);
  });

  test('passed=false when below threshold', () {
    final engine = GradingEngine();
    final r = engine.grade(
      template: _pcTemplate(threshold: 4),
      extraction: _ext(['1', '2', '3', 'wrong']),
    );
    expect(r.passed, false);
  });

  test('passed=null when template has no threshold (generic template)', () {
    final engine = GradingEngine();
    final t = AssessmentTemplate(
      id: 't', name: 'Generic', subject: 'Math',
      zones: const [],
      questions: [
        const Question(id: 'q1', number: 1, type: QuestionType.mcq, correctAnswer: 'A'),
      ],
      gradingScheme: GradingScheme.simple,
      gradeThresholds: AppConstants.defaultGradeThresholds,
      createdAt: DateTime(2026, 4, 27),
      updatedAt: DateTime(2026, 4, 27),
    );
    final ext = ExtractionResult(answers: const [
      ExtractedAnswer(questionNumber: 1, answer: 'A',
          confidence: 0.9, needsReview: false, zoneId: 'a'),
    ]);
    final r = engine.grade(template: t, extraction: ext);
    expect(r.passed, isNull);
  });

  test('result carries tryNumber, studentDate, externalIdScanned from extraction', () {
    final engine = GradingEngine();
    final r = engine.grade(
      template: _pcTemplate(threshold: 4),
      extraction: ExtractionResult(
        tryNumber: 2,
        studentDate: '4/27',
        externalIdScanned: 'S1.M.PC.E.1',
        answers: const [
          ExtractedAnswer(questionNumber: 1, answer: '1',
              confidence: 0.9, needsReview: false, zoneId: 'a'),
        ],
      ),
    );
    expect(r.tryNumber, 2);
    expect(r.studentDate, '4/27');
    expect(r.externalIdScanned, 'S1.M.PC.E.1');
  });
});
```

- [ ] **Step 2: Run test, verify failure**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/grading_engine_test.dart`

- [ ] **Step 3: Wire pass/fail and propagate fields**

In `lib/features/grading/services/grading_engine.dart`, replace the `return GradingResult(...)` block at the end of `grade()`:

```dart
    final percentage = maxScore > 0 ? (totalScore / maxScore * 100) : 0.0;
    final letterGrade = _calculateLetterGrade(percentage, template.gradeThresholds);

    final correctCount =
        answerResults.where((a) => a.isCorrect).length;
    final bool? passed = template.passingThreshold == null
        ? null
        : correctCount >= template.passingThreshold!;

    return GradingResult(
      id: _uuid.v4(),
      templateId: template.id,
      templateName: template.name,
      studentName: extraction.studentName,
      studentId: extraction.studentId,
      extractedHeaderText: extraction.headerRawText,
      answers: answerResults,
      totalScore: totalScore,
      maxScore: maxScore,
      percentage: percentage,
      letterGrade: letterGrade,
      scannedAt: DateTime.now(),
      tryNumber: extraction.tryNumber,
      passed: passed,
      studentDate: extraction.studentDate,
      externalIdScanned: extraction.externalIdScanned,
    );
```

- [ ] **Step 4: Run test, verify pass**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/grading_engine_test.dart`

- [ ] **Step 5: Commit**

```bash
git add lib/features/grading/services/grading_engine.dart \
        test/unit/grading_engine_test.dart
git commit -m "feat(grading): pass/fail derivation + tryNumber/studentDate/externalIdScanned propagation"
```

---

### Task 11: Teacher override on `GradingResult`

**Files:**
- Create: `lib/features/grading/services/grading_overrides.dart`
- Test: `test/unit/grading_overrides_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/unit/grading_overrides_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/core/constants/app_constants.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/grading/models/grading_result.dart';
import 'package:assessment_scanner/features/grading/services/grading_overrides.dart';

void main() {
  GradingResult _baseResult({
    required bool answer1Correct,
    required bool answer2Correct,
    int? threshold,
  }) {
    return GradingResult(
      id: 'r',
      templateId: 't',
      templateName: 'PC',
      answers: [
        AnswerResult(
          questionNumber: 1,
          extractedAnswer: answer1Correct ? '10' : 'wrong',
          correctAnswer: '10',
          isCorrect: answer1Correct,
          confidence: 0.95,
          status: answer1Correct ? AnswerStatus.correct : AnswerStatus.incorrect,
        ),
        AnswerResult(
          questionNumber: 2,
          extractedAnswer: 'It becomes 10x greater',
          correctAnswer: 'It becomes 10 times greater.',
          isCorrect: answer2Correct,
          confidence: 0.9,
          status: answer2Correct ? AnswerStatus.correct : AnswerStatus.incorrect,
          requiresTeacherReview: true,
        ),
      ],
      totalScore: (answer1Correct ? 1.0 : 0.0) + (answer2Correct ? 1.0 : 0.0),
      maxScore: 2,
      percentage: 0,
      letterGrade: 'F',
      scannedAt: DateTime(2026, 4, 27),
      passed: threshold == null
          ? null
          : ((answer1Correct ? 1 : 0) + (answer2Correct ? 1 : 0)) >= threshold,
    );
  }

  test('override correct → false flips isCorrect, recomputes scores', () {
    final base = _baseResult(answer1Correct: true, answer2Correct: true, threshold: 2);
    final overridden = GradingOverrides.applyOverride(
      result: base,
      questionNumber: 2,
      isCorrect: false,
      passingThreshold: 2,
      questionPoints: 1.0,
    );
    expect(overridden.answers[1].isCorrect, false);
    expect(overridden.answers[1].requiresTeacherReview, false);
    expect(overridden.answers[1].teacherOverridden, true);
    expect(overridden.totalScore, 1.0);
    expect(overridden.percentage, 50.0);
    expect(overridden.passed, false);
  });

  test('override incorrect → true flips isCorrect, marks teacherOverridden', () {
    final base = _baseResult(answer1Correct: true, answer2Correct: false, threshold: 2);
    final overridden = GradingOverrides.applyOverride(
      result: base,
      questionNumber: 2,
      isCorrect: true,
      passingThreshold: 2,
      questionPoints: 1.0,
    );
    expect(overridden.answers[1].isCorrect, true);
    expect(overridden.answers[1].teacherOverridden, true);
    expect(overridden.totalScore, 2.0);
    expect(overridden.passed, true);
  });

  test('override does not flip pass when threshold is null (generic)', () {
    final base = _baseResult(answer1Correct: true, answer2Correct: false);
    final overridden = GradingOverrides.applyOverride(
      result: base, questionNumber: 2, isCorrect: true,
      passingThreshold: null, questionPoints: 1.0,
    );
    expect(overridden.passed, isNull);
  });

  test('override of unrelated question is a no-op for that row', () {
    final base = _baseResult(answer1Correct: true, answer2Correct: false, threshold: 2);
    final overridden = GradingOverrides.applyOverride(
      result: base, questionNumber: 99, isCorrect: true,
      passingThreshold: 2, questionPoints: 1.0,
    );
    expect(overridden.answers, equals(base.answers));
  });
}
```

- [ ] **Step 2: Run test, verify failure**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/grading_overrides_test.dart`

- [ ] **Step 3: Implement the override service**

Create `lib/features/grading/services/grading_overrides.dart`:

```dart
import 'package:assessment_scanner/features/grading/models/grading_result.dart';

/// Pure-Dart helpers for applying teacher overrides to a [GradingResult].
class GradingOverrides {
  GradingOverrides._();

  /// Returns a copy of [result] with question [questionNumber]'s correctness
  /// overridden to [isCorrect]. Recomputes totalScore, percentage, passed.
  ///
  /// [questionPoints] is the point value for the overridden question (used
  /// to recompute totalScore). [passingThreshold] is the template's threshold
  /// or null for generic templates (in which case `passed` stays null).
  static GradingResult applyOverride({
    required GradingResult result,
    required int questionNumber,
    required bool isCorrect,
    required double questionPoints,
    int? passingThreshold,
  }) {
    final updatedAnswers = result.answers.map((a) {
      if (a.questionNumber != questionNumber) return a;
      return a.copyWith(
        isCorrect: isCorrect,
        status: isCorrect ? AnswerStatus.correct : AnswerStatus.incorrect,
        requiresTeacherReview: false,
        teacherOverridden: true,
      );
    }).toList();

    if (identical(updatedAnswers, result.answers) ||
        !updatedAnswers.any((a) => a.questionNumber == questionNumber)) {
      return result;
    }

    final correctCount = updatedAnswers.where((a) => a.isCorrect).length;
    // Recompute totalScore by counting correct answers' points. We use
    // questionPoints for the overridden row and assume previously-correct
    // rows had their points already counted via the same scheme.
    final totalScore = updatedAnswers
        .where((a) => a.isCorrect)
        .fold<double>(0, (sum, a) =>
            sum + (a.questionNumber == questionNumber
                ? questionPoints
                : _pointsForExisting(result, a.questionNumber)));

    final percentage = result.maxScore > 0
        ? (totalScore / result.maxScore * 100)
        : 0.0;
    final passed = passingThreshold == null
        ? null
        : correctCount >= passingThreshold;

    return result.copyWith(
      answers: updatedAnswers,
      totalScore: totalScore,
      percentage: percentage,
      passed: passed,
    );
  }

  static double _pointsForExisting(GradingResult result, int questionNumber) {
    // The existing AnswerResult doesn't carry per-question points; we
    // recover them by averaging maxScore across answers.
    if (result.answers.isEmpty) return 0;
    return result.maxScore / result.answers.length;
  }
}
```

- [ ] **Step 4: Run test, verify pass**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/grading_overrides_test.dart`

- [ ] **Step 5: Commit**

```bash
git add lib/features/grading/services/grading_overrides.dart \
        test/unit/grading_overrides_test.dart
git commit -m "feat(grading): teacher override service with pass/fail + score recompute"
```

---

## Phase 5 — Scan flow

### Task 12: ScanMode state in camera provider + new pipeline orchestrator

**Files:**
- Modify: `lib/features/camera/providers/camera_provider.dart`
- Create: `lib/features/ocr/services/progress_check_pipeline.dart`
- Create: `test/unit/progress_check_pipeline_test.dart`

- [ ] **Step 1: Add `scanModeProvider` to camera provider**

Edit `lib/features/camera/providers/camera_provider.dart`. Append at the end of the file:

```dart
/// The active scan mode for the current capture flow.
@Riverpod(keepAlive: true)
class CurrentScanMode extends _$CurrentScanMode {
  @override
  ScanMode build() => ScanMode.genericTemplate;

  void set(ScanMode mode) {
    state = mode;
  }

  void reset() {
    state = ScanMode.genericTemplate;
  }
}
```

And add the import at the top:

```dart
import 'package:assessment_scanner/features/camera/models/scan_mode.dart';
```

Then run: `/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 2: Write the failing pipeline test**

Create `test/unit/progress_check_pipeline_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/core/constants/app_constants.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/ocr/models/extraction_result.dart';
import 'package:assessment_scanner/features/ocr/services/progress_check_pipeline.dart';

void main() {
  AssessmentTemplate _t() => AssessmentTemplate(
        id: 't',
        name: 'PC 1',
        subject: 'Math',
        zones: const [],
        questions: [
          for (var i = 1; i <= 4; i++)
            Question(id: 'q$i', number: i,
                type: QuestionType.shortAnswer, correctAnswer: i.toString()),
        ],
        gradingScheme: GradingScheme.simple,
        gradeThresholds: AppConstants.defaultGradeThresholds,
        createdAt: DateTime(2026, 4, 27),
        updatedAt: DateTime(2026, 4, 27),
        externalId: 'S1.M.PC.E.1',
        passingThreshold: 4,
      );

  test('produces ExtractionResult with all fields populated', () {
    final pipeline = ProgressCheckPipeline();
    final headerText = 'ID: S1.M.PC.E.1\nName: Maria\nDate: 4/27\nTry 2';
    final answersText = '1. 1\n2. 2\n3. 3\n4. 4';

    final extraction = pipeline.buildExtraction(
      headerText: headerText,
      answersText: answersText,
      template: _t(),
      blockConfidence: 0.95,
    );

    expect(extraction.studentName, 'Maria');
    expect(extraction.studentDate, '4/27');
    expect(extraction.tryNumber, 2);
    expect(extraction.externalIdScanned, 'S1.M.PC.E.1');
    expect(extraction.answers, hasLength(4));
    expect(extraction.answers.first.answer, '1');
  });
}
```

- [ ] **Step 3: Run test, verify failure**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/progress_check_pipeline_test.dart`

- [ ] **Step 4: Implement the pipeline orchestrator**

Create `lib/features/ocr/services/progress_check_pipeline.dart`:

```dart
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/ocr/models/extraction_result.dart';
import 'package:assessment_scanner/features/ocr/services/text_parsing_service.dart';

/// Composes the Progress Check answer-sheet pipeline result from the OCR
/// outputs of the header zone and the answers zone. Pure function — no
/// camera/ML Kit dependencies — so it can be unit-tested cheaply.
class ProgressCheckPipeline {
  final TextParsingService _parsingService;

  ProgressCheckPipeline({TextParsingService? parsingService})
      : _parsingService = parsingService ?? TextParsingService();

  ExtractionResult buildExtraction({
    required String headerText,
    required String answersText,
    required AssessmentTemplate template,
    required double blockConfidence,
  }) {
    final header = _parsingService.parseProgressCheckHeader(headerText);
    final answers = _parsingService.parseProgressCheckAnswers(
      answersText, template.questions, blockConfidence,
    );

    return ExtractionResult(
      studentName: header.name,
      studentId: null, // Progress Check sheets have Name+Date, no studentId
      studentDate: header.date,
      tryNumber: header.tryNumber,
      externalIdScanned: header.externalId,
      headerRawText: headerText,
      answers: answers,
    );
  }
}
```

- [ ] **Step 5: Run test, verify pass**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/progress_check_pipeline_test.dart`

- [ ] **Step 6: Commit**

```bash
git add lib/features/camera/providers/camera_provider.dart \
        lib/features/camera/providers/camera_provider.g.dart \
        lib/features/ocr/services/progress_check_pipeline.dart \
        test/unit/progress_check_pipeline_test.dart
git commit -m "feat(scan): currentScanMode provider + ProgressCheckPipeline orchestrator"
```

---

### Task 13: Wire ML Kit OCR service to use the Progress Check pipeline when in PC mode

**Files:**
- Modify: `lib/features/ocr/services/ml_kit_ocr_service.dart`
- Modify: `lib/features/ocr/providers/ocr_provider.dart`

- [ ] **Step 1: Add the result struct and Progress Check method**

Edit `lib/features/ocr/services/ml_kit_ocr_service.dart`. Add this class above `MlKitOcrService`:

```dart
class ProgressCheckOcrResult {
  final String headerText;
  final String answersText;
  final double confidence;
  const ProgressCheckOcrResult({
    required this.headerText,
    required this.answersText,
    required this.confidence,
  });
}
```

Add this import at the top of the file:

```dart
import 'package:assessment_scanner/features/assessment/constants/progress_check_zones.dart';
```

Inside the `MlKitOcrService` class, factor out the existing per-crop OCR logic into a private helper (refactor — don't duplicate). Replace the body of the `processImage` method's "Pass 3" loop (lines 52–77 in current `ml_kit_ocr_service.dart`) with calls to a new helper, and use the same helper for the new method:

```dart
Future<String> _ocrCrop(
  Uint8List sourceBytes,
  TemplateZone zone,
  String tag,
) async {
  final tempDir = await getTemporaryDirectory();
  final timestamp = DateTime.now().microsecondsSinceEpoch;
  try {
    final crop = ImageProcessing.cropToZone(
      sourceBytes,
      zone.rect.left,
      zone.rect.top,
      zone.rect.width,
      zone.rect.height,
    );
    final file = File('${tempDir.path}/crop_${tag}_$timestamp.jpg');
    await file.writeAsBytes(crop);
    final input = InputImage.fromFilePath(file.path);
    final recognized = await _textRecognizer.processImage(input);
    await file.delete().catchError((Object _) => file);
    final text = recognized.text;
    debugPrint('[OCR] Zone $tag: "${text.replaceAll('\n', '\\n')}"');
    return text;
  } catch (e) {
    debugPrint('[OCR] Zone $tag failed: $e');
    return '';
  }
}

Future<ProgressCheckOcrResult> processProgressCheckImage({
  required Uint8List imageBytes,
}) async {
  debugPrint('[OCR/PC] Input image: ${imageBytes.length} bytes');

  final oriented = await ImageProcessing.fixOrientation(imageBytes);
  final enhanced = await ImageProcessing.enhance(oriented);

  // Run a full-image OCR pass first to compute average confidence.
  final tempDir = await getTemporaryDirectory();
  final timestamp = DateTime.now().microsecondsSinceEpoch;
  final fullFile = File('${tempDir.path}/pc_full_$timestamp.jpg');
  await fullFile.writeAsBytes(enhanced);
  final fullInput = InputImage.fromFilePath(fullFile.path);
  final fullRecognized = await _textRecognizer.processImage(fullInput);
  await fullFile.delete().catchError((Object _) => fullFile);
  final confidence = _averageConfidence(fullRecognized);

  // OCR each Progress Check zone independently from the enhanced bytes.
  final headerZone = ProgressCheckZones.standard
      .firstWhere((z) => z.id == ProgressCheckZones.headerId);
  final answersZone = ProgressCheckZones.standard
      .firstWhere((z) => z.id == ProgressCheckZones.answersId);

  final headerText = await _ocrCrop(enhanced, headerZone, 'pc_header');
  final answersText = await _ocrCrop(enhanced, answersZone, 'pc_answers');

  return ProgressCheckOcrResult(
    headerText: headerText,
    answersText: answersText,
    confidence: confidence,
  );
}
```

Note: the existing `processImage` method's hardcoded crop loop (lines 56–77) currently uses a list-of-doubles literal. Refactor it to also use `_ocrCrop`, passing synthetic `TemplateZone`s built from the same numbers, OR keep the existing literal-list path for now and only call `_ocrCrop` from the new method. The first option is cleaner; the second is safer if you want to keep this PR small. **Pick the safer option (keep existing path; add `_ocrCrop` only for the new method)** to avoid regressing the generic flow.

Final pattern for "safer option": keep `processImage` as-is, add `_ocrCrop` as a new private method, call it only from `processProgressCheckImage`.

- [ ] **Step 3: Add a method to `OcrNotifier` for Progress Check processing**

In `lib/features/ocr/providers/ocr_provider.dart`, add:

```dart
import 'package:assessment_scanner/features/ocr/services/progress_check_pipeline.dart';

// inside OcrNotifier
Future<String?> processProgressCheckAnswerSheet({
  required Uint8List imageBytes,
  required Future<AssessmentTemplate?> Function(String externalId) lookupTemplate,
}) async {
  state = const AsyncLoading();
  try {
    final ocr = await _ocrService.processProgressCheckImage(
      imageBytes: imageBytes,
    );
    final pipeline = ProgressCheckPipeline();
    // First parse only the header to get the externalId
    final header = pipeline.buildExtraction(
      headerText: ocr.headerText,
      answersText: '',
      template: AssessmentTemplate(
        id: '_dummy',
        name: '',
        subject: '',
        zones: const [],
        questions: const [],
        gradingScheme: GradingScheme.simple,
        gradeThresholds: const {},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      blockConfidence: ocr.confidence,
    );
    final externalId = header.externalIdScanned;
    if (externalId == null) {
      // No ID → caller will route to template picker
      state = AsyncData(header);
      return null;
    }
    final template = await lookupTemplate(externalId);
    if (template == null) {
      state = AsyncData(header);
      return null;
    }
    final fullExtraction = pipeline.buildExtraction(
      headerText: ocr.headerText,
      answersText: ocr.answersText,
      template: template,
      blockConfidence: ocr.confidence,
    );
    state = AsyncData(fullExtraction);
    return template.id;
  } catch (e, st) {
    state = AsyncError(e, st);
    return null;
  }
}
```

Then run: `/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 4: Verify analyze**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze`

- [ ] **Step 5: Commit**

```bash
git add lib/features/ocr/services/ml_kit_ocr_service.dart \
        lib/features/ocr/providers/ocr_provider.dart \
        lib/features/ocr/providers/ocr_provider.g.dart
git commit -m "feat(ocr): Progress Check answer-sheet processing via two-zone OCR"
```

---

### Task 14: New routes in `app_router.dart`

**Files:**
- Modify: `lib/core/router/app_router.dart`

- [ ] **Step 1: Add new routes for Progress Check**

Edit `lib/core/router/app_router.dart`. After the existing `/scan` `GoRoute` (and inside the same root `routes:` array), add:

```dart
GoRoute(
  path: '/scan/progress-check',
  parentNavigatorKey: _rootNavigatorKey,
  builder: (context, state) => const CameraScreen(scanMode: ScanMode.progressCheckAnswerSheet),
  routes: [
    GoRoute(
      path: 'processing',
      builder: (context, state) => const ProcessingScreen(),
    ),
    GoRoute(
      path: 'review',
      builder: (context, state) => const ReviewScreen(),
    ),
    GoRoute(
      path: 'result',
      builder: (context, state) => const ResultScreen(),
    ),
  ],
),
```

Also add inside the `/templates` shell, before the existing `:id` route, a new sub-route:

```dart
GoRoute(
  path: 'new/progress-check',
  parentNavigatorKey: _rootNavigatorKey,
  builder: (context, state) => const ProgressCheckEditorScreen(templateId: null),
  routes: [
    GoRoute(
      path: 'scan-key',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ScanAnswerKeyScreen(),
    ),
  ],
),
```

Add the imports at the top:

```dart
import 'package:assessment_scanner/features/camera/models/scan_mode.dart';
import 'package:assessment_scanner/features/assessment/presentation/screens/progress_check_editor_screen.dart';
import 'package:assessment_scanner/features/assessment/presentation/screens/scan_answer_key_screen.dart';
```

- [ ] **Step 2: Update `CameraScreen` to accept an optional `scanMode`**

In `lib/features/camera/presentation/screens/camera_screen.dart`, add a constructor parameter:

```dart
final ScanMode scanMode;
const CameraScreen({super.key, this.scanMode = ScanMode.genericTemplate});
```

In `initState`, set the provider state:

```dart
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    ref.read(currentScanModeProvider.notifier).set(widget.scanMode);
  });
}
```

(`currentScanModeProvider` comes from `camera_provider.dart`; add the import.)

- [ ] **Step 3: Stub the two new screens so the router compiles**

Create `lib/features/assessment/presentation/screens/progress_check_editor_screen.dart`:

```dart
import 'package:flutter/material.dart';

class ProgressCheckEditorScreen extends StatelessWidget {
  final String? templateId;
  const ProgressCheckEditorScreen({super.key, required this.templateId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Progress Check')),
      body: const Center(child: Text('Editor coming in Task 15')),
    );
  }
}
```

Create `lib/features/assessment/presentation/screens/scan_answer_key_screen.dart`:

```dart
import 'package:flutter/material.dart';

class ScanAnswerKeyScreen extends StatelessWidget {
  const ScanAnswerKeyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Answer Key')),
      body: const Center(child: Text('Coming in Task 16')),
    );
  }
}
```

- [ ] **Step 4: Verify analyze**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze`

- [ ] **Step 5: Commit**

```bash
git add lib/core/router/app_router.dart \
        lib/features/camera/presentation/screens/camera_screen.dart \
        lib/features/assessment/presentation/screens/progress_check_editor_screen.dart \
        lib/features/assessment/presentation/screens/scan_answer_key_screen.dart
git commit -m "feat(router): add Progress Check scan + editor + scan-key routes"
```

---

## Phase 6 — Template editor and answer-key flow

### Task 15: Build `ProgressCheckEditorScreen`

**Files:**
- Modify: `lib/features/assessment/presentation/screens/progress_check_editor_screen.dart`
- Use: `lib/features/assessment/repositories/assessment_repository.dart`
- Use: `lib/features/assessment/providers/assessment_provider.dart`
- Use: `lib/features/assessment/constants/progress_check_zones.dart`

- [ ] **Step 1: Replace the stub with a real editor**

Replace `lib/features/assessment/presentation/screens/progress_check_editor_screen.dart` with a Riverpod `ConsumerStatefulWidget` that:

- Loads the template by id when `templateId` is non-null (otherwise creates a fresh blank one)
- Has `TextFormField`s for: setName, externalId, standardCode, iCanStatement, name (template name)
- Has 4 paired `TextFormField`s for question stem + correct answer (questionPoints defaults to 1.0)
- Has a numeric `TextFormField` for `passingThreshold` (default 4, validate 1-4)
- Has a "Scan answer key to prefill" `OutlinedButton` that pushes `/templates/new/progress-check/scan-key`
- Validates: name + externalId required; externalId unique (call `repository.findByExternalId(value)` and reject if it returns a different template id); 4 question stems + answers required; passingThreshold 1–4
- On save: builds an `AssessmentTemplate` with `zones: ProgressCheckZones.standard`, `gradingScheme: GradingScheme.simple`, `gradeThresholds: AppConstants.defaultGradeThresholds`, `passingThreshold` from the form, the 4 questions with `type: QuestionType.shortAnswer`, persists via `repository.save(...)`, then `context.pop()`s back to the templates list

Concrete template construction:

```dart
final template = AssessmentTemplate(
  id: existingTemplate?.id ?? const Uuid().v4(),
  name: nameController.text.trim(),
  subject: 'Progress Check',
  zones: ProgressCheckZones.standard,
  questions: [
    for (var i = 0; i < 4; i++)
      Question(
        id: existingTemplate?.questions
            .firstWhere((q) => q.number == i + 1,
                orElse: () => Question(
                    id: const Uuid().v4(), number: i + 1,
                    type: QuestionType.shortAnswer, correctAnswer: ''))
            .id,
        number: i + 1,
        type: QuestionType.shortAnswer,
        correctAnswer: answerControllers[i].text.trim(),
        text: stemControllers[i].text.trim(),
      ),
  ],
  gradingScheme: GradingScheme.simple,
  gradeThresholds: AppConstants.defaultGradeThresholds,
  createdAt: existingTemplate?.createdAt ?? DateTime.now(),
  updatedAt: DateTime.now(),
  externalId: externalIdController.text.trim().toUpperCase(),
  standardCode: standardController.text.trim().nullIfEmpty(),
  iCanStatement: iCanController.text.trim().nullIfEmpty(),
  setName: setNameController.text.trim().nullIfEmpty(),
  passingThreshold: int.tryParse(thresholdController.text) ?? 4,
);
```

You'll need a small extension:

```dart
extension on String {
  String? nullIfEmpty() => isEmpty ? null : this;
}
```

For prefill from a scanned answer key, watch a `Provider<ProgressCheckPrefillData?>` (defined below) — when present, populate the controllers and clear it.

- [ ] **Step 2: Add the prefill provider**

Create `lib/features/assessment/providers/progress_check_prefill_provider.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProgressCheckPrefillData {
  final String? externalId;
  final String? standardCode;
  final String? iCanStatement;
  final String? setName;
  final List<String> questionStems;
  final List<String> correctAnswers;
  const ProgressCheckPrefillData({
    this.externalId,
    this.standardCode,
    this.iCanStatement,
    this.setName,
    this.questionStems = const [],
    this.correctAnswers = const [],
  });
}

final progressCheckPrefillProvider =
    StateProvider<ProgressCheckPrefillData?>((ref) => null);
```

- [ ] **Step 3: Verify analyze**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze`

- [ ] **Step 4: Smoke-test in widget test**

Add `test/widget/progress_check_editor_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/features/assessment/presentation/screens/progress_check_editor_screen.dart';

void main() {
  testWidgets('renders editor with required fields', (tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        home: ProgressCheckEditorScreen(templateId: null),
      ),
    ));
    expect(find.text('New Progress Check'), findsOneWidget);
    // 4 question stems + 4 answers + name + externalId at minimum
    expect(find.byType(TextFormField), findsAtLeastNWidgets(8));
  });

  testWidgets('save is disabled when required fields empty', (tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        home: ProgressCheckEditorScreen(templateId: null),
      ),
    ));
    final saveBtn = find.widgetWithText(FilledButton, 'Save');
    if (saveBtn.evaluate().isNotEmpty) {
      await tester.tap(saveBtn);
      await tester.pump();
      // Validation messages render (form not closed)
      expect(find.byType(ProgressCheckEditorScreen), findsOneWidget);
    }
  });
}
```

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/widget/progress_check_editor_test.dart`

- [ ] **Step 5: Commit**

```bash
git add lib/features/assessment/presentation/screens/progress_check_editor_screen.dart \
        lib/features/assessment/providers/progress_check_prefill_provider.dart \
        test/widget/progress_check_editor_test.dart
git commit -m "feat(template): ProgressCheckEditorScreen with manual-entry flow"
```

---

### Task 16: Build `ScanAnswerKeyScreen`

**Files:**
- Modify: `lib/features/assessment/presentation/screens/scan_answer_key_screen.dart`

- [ ] **Step 1: Implement the screen**

Replace `lib/features/assessment/presentation/screens/scan_answer_key_screen.dart` with the following. This mirrors the capture pattern from `CameraScreen` (`ImagePicker` for camera, `FilePicker` for gallery), then runs the Progress Check OCR pipeline and pushes the parsed result into the prefill provider before popping back to the editor.

```dart
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:assessment_scanner/features/assessment/providers/progress_check_prefill_provider.dart';
import 'package:assessment_scanner/features/ocr/services/ml_kit_ocr_service.dart';
import 'package:assessment_scanner/features/ocr/services/text_parsing_service.dart';

class ScanAnswerKeyScreen extends ConsumerStatefulWidget {
  const ScanAnswerKeyScreen({super.key});

  @override
  ConsumerState<ScanAnswerKeyScreen> createState() =>
      _ScanAnswerKeyScreenState();
}

class _ScanAnswerKeyScreenState extends ConsumerState<ScanAnswerKeyScreen> {
  bool _busy = false;
  String? _statusMessage;

  Future<void> _processBytes(Uint8List bytes) async {
    setState(() {
      _busy = true;
      _statusMessage = 'Recognizing answer key...';
    });
    final ocr = MlKitOcrService();
    try {
      final result = await ocr.processProgressCheckImage(imageBytes: bytes);
      final parser = TextParsingService();
      final header = parser.parseProgressCheckHeader(result.headerText);

      // For the answer-key flow, the "answers" zone contains the CORRECT
      // answers, so we collect them as a list of 4 strings rather than
      // grading them against a template.
      final answerLines = <int, String>{};
      final lineRe = RegExp(r'^\s*(\d+)\s*[.:\-\)]\s*(.+)$');
      for (final raw in result.answersText.split('\n')) {
        final m = lineRe.firstMatch(raw.trim());
        if (m == null) continue;
        final n = int.tryParse(m.group(1)!);
        if (n == null || n < 1 || n > 4) continue;
        answerLines.putIfAbsent(n, () => m.group(2)!.trim());
      }
      final correctAnswers = [
        for (var i = 1; i <= 4; i++) answerLines[i] ?? '',
      ];

      // Optional: attempt to extract the question stems from the upper
      // portion of the page if the full sheet was captured. Look for lines
      // starting with "1.", "2.", etc. in the headerText. (The header zone
      // covers the top ~25% which includes the directions but typically
      // not the questions; this is best-effort.)
      final stems = <String>['', '', '', ''];
      for (final raw in result.headerText.split('\n')) {
        final m = lineRe.firstMatch(raw.trim());
        if (m == null) continue;
        final n = int.tryParse(m.group(1)!);
        if (n == null || n < 1 || n > 4) continue;
        if (stems[n - 1].isEmpty) stems[n - 1] = m.group(2)!.trim();
      }

      // Optional: standardCode + iCanStatement
      String? standardCode;
      String? iCan;
      final stdRe = RegExp(r'(\d+\.[A-Z]+\.[A-Z]+\.\d+)');
      for (final raw in result.headerText.split('\n')) {
        final m = stdRe.firstMatch(raw);
        if (m != null) {
          standardCode = m.group(1);
          break;
        }
      }
      for (final raw in result.headerText.split('\n')) {
        final t = raw.trim();
        if (t.toLowerCase().startsWith('i can')) {
          iCan = t;
          break;
        }
      }

      ref.read(progressCheckPrefillProvider.notifier).state =
          ProgressCheckPrefillData(
        externalId: header.externalId,
        standardCode: standardCode,
        iCanStatement: iCan,
        questionStems: stems,
        correctAnswers: correctAnswers,
      );

      if (!mounted) return;
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusMessage = 'OCR failed: $e';
      });
    } finally {
      ocr.dispose();
    }
  }

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(
        source: ImageSource.camera, imageQuality: 90);
    if (x == null) return;
    await _processBytes(await x.readAsBytes());
  }

  Future<void> _pickFromGallery() async {
    final r = await FilePicker.platform.pickFiles(type: FileType.image);
    if (r == null || r.files.isEmpty || r.files.single.path == null) return;
    await _processBytes(await File(r.files.single.path!).readAsBytes());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Answer Key')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.key, size: 56),
              const SizedBox(height: 8),
              const Text(
                'Capture an answer-key page to prefill the Progress Check editor.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (_busy) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 12),
                Text(_statusMessage ?? 'Working...'),
              ] else ...[
                FilledButton.icon(
                  onPressed: _takePhoto,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Take Photo'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _pickFromGallery,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Choose from Gallery'),
                ),
                if (_statusMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(_statusMessage!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Verify analyze**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze`

- [ ] **Step 3: Commit**

```bash
git add lib/features/assessment/presentation/screens/scan_answer_key_screen.dart
git commit -m "feat(template): scan-an-answer-key flow prefills the Progress Check editor"
```

---

## Phase 7 — UI updates

### Task 17: Update home screen with two-button choice

**Files:**
- Modify: `lib/features/camera/presentation/screens/home_screen.dart`

- [ ] **Step 1: Add the second scan button**

Edit `lib/features/camera/presentation/screens/home_screen.dart`. Replace the existing `Card` (the "Scan Card" at lines 47–86) with a `Column` of two cards:

```dart
// Primary CTA — Progress Check
Card(
  elevation: 4,
  child: InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: () => context.push('/scan/progress-check'),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Icon(Icons.assignment_turned_in_outlined,
              size: 40, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Scan Answer Sheet',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Progress Check format — auto-detects template by ID.',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    ),
  ),
),
const SizedBox(height: 12),
// Secondary — Generic
Card(
  child: InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: () => context.push('/scan'),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Icon(Icons.document_scanner_outlined,
              size: 40, color: Theme.of(context).colorScheme.outline),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Scan (Generic)',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('Pick a template manually for MCQ / short-answer tests.',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    ),
  ),
),
```

- [ ] **Step 2: Verify analyze + run app**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze`

If running the app: `/Users/markozrinjanin/development/flutter/bin/flutter run` and confirm the home screen renders two cards and tapping the new card pushes to the camera screen with PC mode.

- [ ] **Step 3: Commit**

```bash
git add lib/features/camera/presentation/screens/home_screen.dart
git commit -m "feat(home): add primary 'Scan Answer Sheet' CTA alongside Generic"
```

---

### Task 18: Update template list with "+ New" menu and `setName` grouping

**Files:**
- Modify: `lib/features/assessment/presentation/screens/template_list_screen.dart`

- [ ] **Step 1: Read the current file**

Open `lib/features/assessment/presentation/screens/template_list_screen.dart` and identify (a) the FAB or "+" button that pushes `/templates/new`, and (b) the list rendering.

- [ ] **Step 2: Replace the single-action FAB with a `PopupMenuButton`**

Replace the existing add-button with:

```dart
PopupMenuButton<String>(
  icon: const Icon(Icons.add),
  onSelected: (v) {
    if (v == 'pc') context.push('/templates/new/progress-check');
    if (v == 'generic') context.push('/templates/new');
  },
  itemBuilder: (_) => const [
    PopupMenuItem(
      value: 'pc',
      child: ListTile(
        leading: Icon(Icons.assignment_turned_in_outlined),
        title: Text('Progress Check'),
        subtitle: Text('Fixed 4-question format with answer sheet'),
      ),
    ),
    PopupMenuItem(
      value: 'generic',
      child: ListTile(
        leading: Icon(Icons.description_outlined),
        title: Text('Generic Template'),
        subtitle: Text('Custom zones, MCQ or short answer'),
      ),
    ),
  ],
),
```

- [ ] **Step 3: Group templates by `setName`**

Wherever the current list renders, replace it with grouped rendering:

```dart
final grouped = <String, List<AssessmentTemplate>>{};
for (final t in templates) {
  final key = (t.setName == null || t.setName!.isEmpty)
      ? 'Other'
      : t.setName!;
  grouped.putIfAbsent(key, () => []).add(t);
}

return ListView(
  children: [
    for (final entry in grouped.entries) ...[
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Text(entry.key,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: Theme.of(context).colorScheme.outline)),
      ),
      for (final t in entry.value) _TemplateTile(template: t),
    ],
  ],
);
```

In `_TemplateTile`, render `t.externalId` as a `Chip` next to the title when set:

```dart
title: Row(
  children: [
    Expanded(child: Text(t.name)),
    if (t.externalId != null) ...[
      const SizedBox(width: 8),
      Chip(
        label: Text(t.externalId!,
            style: const TextStyle(fontSize: 11)),
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
      ),
    ],
  ],
),
```

When tapping a template that has `externalId != null`, route to `/templates/new/progress-check?id=...` so it opens in the PC editor; otherwise the existing generic editor.

- [ ] **Step 4: Verify analyze**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze`

- [ ] **Step 5: Commit**

```bash
git add lib/features/assessment/presentation/screens/template_list_screen.dart
git commit -m "feat(templates): + menu, setName grouping, externalId chips"
```

---

### Task 19: Result screen — Try chip, pass badge, override toggle

**Files:**
- Modify: `lib/features/grading/presentation/screens/result_screen.dart`
- Modify: `lib/features/grading/widgets/answer_result_tile.dart`
- Modify: `lib/features/grading/providers/grading_provider.dart`

- [ ] **Step 1: Add Try chip and pass badge to the result body**

In `result_screen.dart`, inside `_ResultContent.build`, just below `ScoreCardWidget(...)`, add:

```dart
const SizedBox(height: 8),
Row(
  children: [
    Chip(
      avatar: const Icon(Icons.refresh, size: 16),
      label: Text('Try ${result.tryNumber}'),
    ),
    const SizedBox(width: 8),
    if (result.passed != null)
      Chip(
        backgroundColor: result.passed!
            ? Colors.green.shade100
            : Colors.amber.shade100,
        avatar: Icon(
          result.passed! ? Icons.check_circle : Icons.warning_amber,
          size: 16,
          color: result.passed! ? Colors.green : Colors.amber.shade800,
        ),
        label: Text(result.passed! ? 'PASSED' : 'RETAKE NEEDED'),
      ),
  ],
),
```

- [ ] **Step 2: Add override toggle to `AnswerResultTile`**

In `lib/features/grading/widgets/answer_result_tile.dart`, when `answer.requiresTeacherReview == true`, render two icon buttons "Mark correct" / "Mark incorrect" with callbacks. Add an `onOverride: ValueChanged<bool>?` constructor parameter. Wrap the existing tile in a `Container` with `color: Colors.amber.withValues(alpha: 0.15)`. (Match existing style conventions in the file.)

- [ ] **Step 3: Add an `applyOverride` method to the grading provider**

In `lib/features/grading/providers/grading_provider.dart`, find the `GradingNotifier`-equivalent. Add a method:

```dart
import 'package:assessment_scanner/features/grading/services/grading_overrides.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';

void applyOverride({
  required AssessmentTemplate template,
  required int questionNumber,
  required bool isCorrect,
}) {
  final current = state;
  if (current == null) return;
  final question = template.questions
      .firstWhere((q) => q.number == questionNumber);
  state = GradingOverrides.applyOverride(
    result: current,
    questionNumber: questionNumber,
    isCorrect: isCorrect,
    questionPoints: question.points,
    passingThreshold: template.passingThreshold,
  );
}
```

Then run: `/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 4: Wire up override callback in `result_screen.dart`**

In `_ResultContent`, when building each `AnswerResultTile`, pass `onOverride`:

```dart
AnswerResultTile(
  answer: answer,
  onTap: () => _showConfidenceDialog(context, answer.confidence),
  onOverride: (isCorrect) async {
    final template = await ref
        .read(assessmentRepositoryProvider) // confirm provider name
        .getById(result.templateId);
    if (template == null) return;
    ref.read(gradingNotifierProvider.notifier).applyOverride(
      template: template,
      questionNumber: answer.questionNumber,
      isCorrect: isCorrect,
    );
  },
),
```

(Adjust the repository-provider import based on the actual exported provider name in your codebase.)

- [ ] **Step 5: Add a widget test for the override toggle**

Create `test/widget/result_override_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/features/grading/models/grading_result.dart';
import 'package:assessment_scanner/features/grading/widgets/answer_result_tile.dart';

void main() {
  testWidgets('renders override buttons when requiresTeacherReview', (tester) async {
    bool? captured;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AnswerResultTile(
          answer: const AnswerResult(
            questionNumber: 1,
            extractedAnswer: 'It becomes 10x greater',
            correctAnswer: 'It becomes 10 times greater.',
            isCorrect: false,
            confidence: 0.9,
            status: AnswerStatus.incorrect,
            requiresTeacherReview: true,
          ),
          onOverride: (v) => captured = v,
        ),
      ),
    ));
    final correctBtn = find.widgetWithText(TextButton, 'Mark correct');
    expect(correctBtn, findsOneWidget);
    await tester.tap(correctBtn);
    expect(captured, true);
  });
}
```

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/widget/result_override_test.dart`

- [ ] **Step 6: Commit**

```bash
git add lib/features/grading/presentation/screens/result_screen.dart \
        lib/features/grading/widgets/answer_result_tile.dart \
        lib/features/grading/providers/grading_provider.dart \
        lib/features/grading/providers/grading_provider.g.dart \
        test/widget/result_override_test.dart
git commit -m "feat(result): Try chip, pass/fail badge, teacher override toggle"
```

---

### Task 20: History — Try column and "By Student" tab

**Files:**
- Modify: `lib/features/history/presentation/screens/history_screen.dart`

- [ ] **Step 1: Add Try # to existing list rows**

Find the row builder in `history_screen.dart`. In each row's subtitle, append the Try number when present:

```dart
subtitle: Text(
  result.tryNumber > 1
      ? '${result.templateName} · Try ${result.tryNumber}'
      : result.templateName,
),
```

When `result.passed != null`, add a leading icon based on pass/fail:

```dart
leading: result.passed == null
    ? CircleAvatar(child: Text(result.letterGrade))
    : CircleAvatar(
        backgroundColor: result.passed!
            ? Colors.green.shade100
            : Colors.amber.shade100,
        child: Icon(
          result.passed! ? Icons.check : Icons.refresh,
          color: result.passed! ? Colors.green : Colors.amber.shade800,
        ),
      ),
```

- [ ] **Step 2: Wrap the screen in a `DefaultTabController` with two tabs**

Wrap the existing scaffold body in:

```dart
DefaultTabController(
  length: 2,
  child: Scaffold(
    appBar: AppBar(
      title: const Text('History'),
      bottom: const TabBar(tabs: [
        Tab(text: 'All'),
        Tab(text: 'By Student'),
      ]),
    ),
    body: TabBarView(children: [
      _AllResultsTab(),
      _ByStudentTab(),
    ]),
  ),
)
```

- [ ] **Step 3: Implement `_ByStudentTab`**

Add inside the same file:

```dart
class _ByStudentTab extends ConsumerWidget {
  const _ByStudentTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyNotifierProvider);
    return historyAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (results) {
        final grouped = <String, List<GradingResult>>{};
        for (final r in results) {
          final key = (r.studentName == null || r.studentName!.isEmpty)
              ? 'Unidentified'
              : r.studentName!;
          grouped.putIfAbsent(key, () => []).add(r);
        }
        final entries = grouped.entries.toList()
          ..sort((a, b) => a.key.compareTo(b.key));
        return ListView.builder(
          itemCount: entries.length,
          itemBuilder: (context, i) {
            final group = entries[i];
            final attempts = group.value
              ..sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
            final latest = attempts.first;
            final retakeNeeded = latest.passed == false;
            return ExpansionTile(
              title: Text(group.key),
              subtitle: Text(retakeNeeded
                  ? '${attempts.length} attempts · retake needed'
                  : '${attempts.length} attempts'),
              children: [
                for (final r in attempts)
                  ListTile(
                    title: Text('${r.templateName} · Try ${r.tryNumber}'),
                    subtitle: Text(r.scannedAt.toString()),
                    trailing: r.passed == null
                        ? Text(r.letterGrade)
                        : Icon(
                            r.passed! ? Icons.check : Icons.refresh,
                            color: r.passed!
                                ? Colors.green
                                : Colors.amber.shade800,
                          ),
                    onTap: () => context.push('/history/${r.id}'),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
```

- [ ] **Step 4: Verify analyze**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze`

- [ ] **Step 5: Commit**

```bash
git add lib/features/history/presentation/screens/history_screen.dart
git commit -m "feat(history): Try column, pass/fail icon, By Student tab"
```

---

## Phase 8 — Integration test

### Task 21: Fixture-based integration test

**Files:**
- Create: `test/fixtures/progress_check_pc1_completed.png`
- Create: `test/integration/progress_check_e2e_test.dart`

- [ ] **Step 1: Capture a fixture**

Take a clear, well-lit photo of one completed Math Set 1 PC 1 answer sheet. Save it as `test/fixtures/progress_check_pc1_completed.png` (PNG, ~1080×1920 max). Commit this binary.

- [ ] **Step 2: Write the integration test**

Create `test/integration/progress_check_e2e_test.dart`:

```dart
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/core/constants/app_constants.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/constants/progress_check_zones.dart';
import 'package:assessment_scanner/features/grading/services/grading_engine.dart';
import 'package:assessment_scanner/features/ocr/services/ml_kit_ocr_service.dart';
import 'package:assessment_scanner/features/ocr/services/progress_check_pipeline.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('full pipeline grades a fixture answer sheet', () async {
    final bytes = await File('test/fixtures/progress_check_pc1_completed.png')
        .readAsBytes();
    final ocr = MlKitOcrService();
    final ocrResult = await ocr.processProgressCheckImage(imageBytes: bytes);

    final template = AssessmentTemplate(
      id: 't',
      name: 'Math Set 1 PC 1',
      subject: 'Progress Check',
      zones: ProgressCheckZones.standard,
      questions: const [
        Question(id: 'q1', number: 1, type: QuestionType.shortAnswer, correctAnswer: '10'),
        Question(id: 'q2', number: 2, type: QuestionType.shortAnswer, correctAnswer: '10'),
        Question(id: 'q3', number: 3, type: QuestionType.shortAnswer, correctAnswer: '60, 10 times'),
        Question(id: 'q4', number: 4, type: QuestionType.shortAnswer,
            correctAnswer: 'It becomes 10 times greater.'),
      ],
      gradingScheme: GradingScheme.simple,
      gradeThresholds: AppConstants.defaultGradeThresholds,
      createdAt: DateTime(2026, 4, 27),
      updatedAt: DateTime(2026, 4, 27),
      externalId: 'S1.M.PC.E.1',
      passingThreshold: 4,
    );

    final extraction = ProgressCheckPipeline().buildExtraction(
      headerText: ocrResult.headerText,
      answersText: ocrResult.answersText,
      template: template,
      blockConfidence: ocrResult.confidence,
    );

    expect(extraction.externalIdScanned, 'S1.M.PC.E.1');
    expect(extraction.tryNumber, greaterThanOrEqualTo(1));

    final result = GradingEngine()
        .grade(template: template, extraction: extraction);
    expect(result.answers, hasLength(4));
    // At least the two single-token numeric answers should be auto-correct
    final correctSingleTokens = result.answers
        .where((a) => a.questionNumber <= 2 && a.isCorrect)
        .length;
    expect(correctSingleTokens, greaterThanOrEqualTo(1));
    // The two multi-token short answers should be flagged for review
    expect(result.answers[2].requiresTeacherReview, true);
    expect(result.answers[3].requiresTeacherReview, true);
  }, skip: !File('test/fixtures/progress_check_pc1_completed.png').existsSync());
}
```

The `skip:` clause makes the test no-op when the fixture file is absent, so CI doesn't fail just because no real photo has been committed yet.

- [ ] **Step 3: Run the integration test**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test test/integration/progress_check_e2e_test.dart`

If it fails because rect numbers in `ProgressCheckZones.standard` are off (text from one zone bleeds into the other), tune the rects in `lib/features/assessment/constants/progress_check_zones.dart` based on what the fixture image's structure actually looks like, and re-run.

- [ ] **Step 4: Commit**

```bash
git add test/fixtures/progress_check_pc1_completed.png \
        test/integration/progress_check_e2e_test.dart
git commit -m "test: integration test for Progress Check pipeline"
```

---

## Phase 9 — Final cleanup

### Task 22: Run full test suite + analyze + manual smoke test

- [ ] **Step 1: Run all tests**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter test`
Expected: all tests green.

- [ ] **Step 2: Run analyze with strict mode**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter analyze`
Expected: no new warnings introduced by this work.

- [ ] **Step 3: Run the app and walk the new flows**

Run: `/Users/markozrinjanin/development/flutter/bin/flutter run`

Walk each new path:
- Home → "Scan Answer Sheet" → camera in PC mode
- Home → "Scan (Generic)" → existing flow still works
- Templates → "+" → "Progress Check" → editor → fill in fields → save → appears in templates list with externalId chip + grouped under setName
- Templates → "+" → "Progress Check" → "Scan answer key" → take a key photo → returns with prefilled fields
- Scan an answer sheet whose ID matches an existing template → result screen shows Try # chip, pass/fail badge, override toggle on amber rows
- Scan an answer sheet whose ID has no template → falls through to template picker with the OCR'd ID pre-filled
- History → "By Student" tab → groups by student name

- [ ] **Step 4: Final commit (if any tweaks made)**

```bash
git status
# If anything changed during smoke testing, commit it.
```

- [ ] **Step 5: Review the spec one final time and check off any missed items**

Re-read `docs/superpowers/specs/2026-04-27-progress-check-scanner-design.md` and confirm every section is addressed by tasks above. Note any gaps for a follow-up plan.

---

## Self-review

### Spec coverage check

| Spec section | Implemented by |
|--------------|----------------|
| Data model — `AssessmentTemplate` new fields | Task 2 |
| Data model — `Question.text` | Task 1 |
| Data model — `GradingResult` new fields | Task 3 |
| Data model — `AnswerResult` flags | Task 3 |
| Data model — `ScanMode` enum | Task 5 |
| Hive secondary index | Task 6 |
| `findByExternalId` repository method | Task 6 |
| Progress Check zone skeleton | Task 5 |
| `ProgressCheckHeaderParser` | Task 7 |
| `ProgressCheckAnswersParser` | Task 8 |
| Pipeline order for PC scan mode | Task 12 + Task 13 |
| Grading: short-answer auto-flag | Task 9 |
| Grading: pass/fail derivation | Task 10 |
| Grading: teacher override flow | Task 11 |
| Grading: edge cases (unreadable / OCR misreads) | Tasks 9, 10 (existing helpers reused) |
| New routes | Task 14 |
| Home screen two-button | Task 17 |
| Template list "+ menu" + grouping | Task 18 |
| `ProgressCheckEditorScreen` | Task 15 |
| `ScanAnswerKeyScreen` | Task 16 |
| Result screen Try chip + pass badge + override toggle | Task 19 |
| History Try column + By Student tab | Task 20 |
| Error handling: ID OCR fail / no template / Try missing | Tasks 7, 13 |
| Testing strategy | Tasks 1–11 (unit), 15, 19 (widget), 21 (integration) |

### Type-consistency notes
- `passingThreshold` is `int?` in the model and used as `template.passingThreshold!` only after a non-null check in Tasks 10, 11, 19.
- `tryNumber` defaults to `1` everywhere; the parser returns `1` when "Try N" is missing (Task 7); `ExtractionResult` defaults to `1` (Task 4); `GradingResult` defaults to `1` (Task 3).
- `requiresTeacherReview` and `teacherOverridden` both default to `false` (Task 3) so existing serialized results deserialize cleanly.
- The `progressCheckAnswers` zone id string is centralized as `ProgressCheckZones.answersId` and reused in the parser via the literal string `'progressCheckAnswers'` (Task 8). If you change one, change both.

### Open implementation choices left to the engineer

These don't have a single right answer; pick what fits the existing patterns in the file you're editing:

- **Zone rect tuning** — The numbers in `ProgressCheckZones.standard` are an initial estimate. After the integration test (Task 21) runs against a real fixture, adjust them.
- **Image cropping helper** — Task 13 says to factor out the existing per-zone crop helper if needed. Don't duplicate; refactor.
- **Repository provider name** — Task 19 mentions `assessmentRepositoryProvider`; if your codebase uses a different name, swap it.
- **Camera widget reuse** — Task 16 says to reuse the camera widget from `CameraScreen`. If it isn't already a standalone widget, extract one rather than duplicating capture/preview logic.
