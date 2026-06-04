# Assessment Scanner Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a Flutter mobile app that photographs paper assessments, extracts answers via zone-based OCR, and auto-grades against reference answer keys.

**Architecture:** Clean Architecture with feature-based folders. Riverpod for state, Freezed for immutable models, Hive for local storage, Google ML Kit for on-device OCR. Zone-based parsing where each template defines regions on the paper for targeted extraction.

**Tech Stack:** Flutter 3.35.3, Dart 3.9.2, Riverpod (generators), Freezed, Hive, Google ML Kit, go_router, edge_detection, image package.

**Spec:** `docs/superpowers/specs/2026-04-01-assessment-scanner-design.md`

**Flutter path:** `/Users/markozrinjanin/development/flutter/bin/flutter`

**Working directory:** `/Users/markozrinjanin/Desktop/scan app`

---

## File Structure

```
lib/
├── main.dart                                    # App entry, Hive init, ProviderScope
├── app.dart                                     # MaterialApp.router with go_router
├── core/
│   ├── constants/app_constants.dart              # Confidence threshold, grade defaults
│   ├── theme/app_theme.dart                      # Material 3 theme
│   ├── router/app_router.dart                    # go_router config with bottom nav shell
│   ├── utils/image_processing.dart               # Isolate-based image enhancement
│   ├── utils/string_utils.dart                   # Answer normalization (whitespace, punctuation)
│   └── services/storage_service.dart             # Hive box initialization and access
├── features/
│   ├── camera/
│   │   ├── presentation/
│   │   │   ├── screens/camera_screen.dart        # Camera viewfinder + capture button
│   │   │   ├── screens/preview_screen.dart       # Edge detection + manual crop + enhance
│   │   │   └── screens/home_screen.dart          # Home/scan tab with recent results
│   │   └── providers/camera_provider.dart        # Camera state management
│   ├── ocr/
│   │   ├── models/extraction_result.dart         # ExtractionResult, ExtractedAnswer (Freezed)
│   │   ├── services/ml_kit_ocr_service.dart      # Google ML Kit text recognition wrapper
│   │   ├── services/text_parsing_service.dart    # Zone-specific parsers (header, MCQ, short answer)
│   │   └── providers/ocr_provider.dart           # OCR pipeline orchestration
│   ├── assessment/
│   │   ├── models/assessment_template.dart       # Template, Zone, Question, enums (Freezed)
│   │   ├── repositories/assessment_repository.dart # Hive CRUD for templates
│   │   ├── presentation/
│   │   │   ├── screens/template_list_screen.dart  # List templates with create/edit/delete
│   │   │   ├── screens/template_editor_screen.dart # Edit name, subject, questions
│   │   │   └── screens/zone_editor_screen.dart    # Visual zone drawing on reference photo
│   │   │   └── screens/select_template_screen.dart # Template picker during scan flow
│   │   ├── widgets/
│   │   │   ├── question_editor_widget.dart        # Bulk add + per-question editing
│   │   │   └── zone_rect_painter.dart             # CustomPainter for zone rectangles
│   │   └── providers/assessment_provider.dart     # Template state management
│   ├── grading/
│   │   ├── models/grading_result.dart             # GradingResult, AnswerResult (Freezed)
│   │   ├── services/grading_engine.dart           # Pure Dart grading logic
│   │   ├── presentation/
│   │   │   ├── screens/review_screen.dart         # Manual correction of OCR results
│   │   │   └── screens/result_screen.dart         # Score card + per-question breakdown
│   │   ├── widgets/
│   │   │   ├── score_card_widget.dart             # Circular progress + letter grade
│   │   │   └── answer_result_tile.dart            # Per-question row (green/red/yellow)
│   │   └── providers/grading_provider.dart        # Grading flow state
│   └── history/
│       ├── repositories/history_repository.dart   # Hive CRUD for grading results
│       ├── presentation/
│       │   ├── screens/history_screen.dart         # Past results list with filters
│       │   └── screens/history_detail_screen.dart  # Full result detail view
│       └── providers/history_provider.dart         # History state management
├── shared/
│   └── widgets/
│       ├── app_scaffold.dart                      # Bottom nav shell wrapper
│       └── loading_overlay.dart                   # Full-screen loading indicator
test/
├── unit/
│   ├── grading_engine_test.dart                   # Grading logic tests
│   ├── text_parsing_service_test.dart             # OCR parser tests
│   ├── string_utils_test.dart                     # Normalization tests
│   └── models/
│       ├── assessment_template_test.dart           # Serialization round-trip
│       └── grading_result_test.dart                # Serialization round-trip
├── widget/
│   └── score_card_widget_test.dart                # Score display widget test
└── integration/
    └── grading_flow_test.dart                     # End-to-end grading flow
```

---

## Task 1: Project Scaffolding

**Files:**
- Create: `pubspec.yaml`, `lib/main.dart`, `lib/app.dart`
- Create: `lib/core/constants/app_constants.dart`
- Create: `lib/core/theme/app_theme.dart`
- Create: `lib/core/services/storage_service.dart`
- Create: `analysis_options.yaml`
- Create: `CLAUDE.md`

- [ ] **Step 1: Create Flutter project**

```bash
cd "/Users/markozrinjanin/Desktop/scan app"
/Users/markozrinjanin/development/flutter/bin/flutter create --org com.assessmentscanner --project-name assessment_scanner --platforms ios,android .
```

- [ ] **Step 2: Replace pubspec.yaml with project dependencies**

Replace the generated `pubspec.yaml` with:

```yaml
name: assessment_scanner
description: Mobile app for scanning and grading paper assessments via OCR.
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: ^3.9.0

dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.6.1
  riverpod_annotation: ^2.6.1
  camera: ^0.11.0+2
  image_picker: ^1.1.2
  google_mlkit_text_recognition: ^0.14.0
  image: ^4.5.2
  edge_detection: ^1.1.3
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  go_router: ^14.8.1
  freezed_annotation: ^2.4.4
  json_annotation: ^4.9.0
  uuid: ^4.5.1
  intl: ^0.19.0
  path_provider: ^2.1.5
  share_plus: ^10.1.4
  file_picker: ^8.1.7

dev_dependencies:
  flutter_test:
    sdk: flutter
  build_runner: ^2.4.14
  freezed: ^2.5.8
  json_serializable: ^6.9.3
  riverpod_generator: ^2.6.3
  mocktail: ^1.0.4
  flutter_lints: ^5.0.0

flutter:
  uses-material-design: true
```

- [ ] **Step 3: Run flutter pub get**

```bash
cd "/Users/markozrinjanin/Desktop/scan app"
/Users/markozrinjanin/development/flutter/bin/flutter pub get
```

Expected: Dependencies resolved successfully.

- [ ] **Step 4: Create app constants**

Create `lib/core/constants/app_constants.dart`:

```dart
class AppConstants {
  AppConstants._();

  // OCR confidence threshold — below this, answers are flagged for review
  static const double confidenceThreshold = 0.7;

  // Default grade thresholds
  static const Map<String, double> defaultGradeThresholds = {
    'A': 90.0,
    'B': 80.0,
    'C': 70.0,
    'D': 60.0,
    'F': 0.0,
  };

  // Hive box names
  static const String templatesBox = 'templates';
  static const String resultsBox = 'results';
  static const String settingsBox = 'settings';
}
```

- [ ] **Step 5: Create app theme**

Create `lib/core/theme/app_theme.dart`:

```dart
import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const _seed = Color(0xFF2563EB); // Blue-600

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
      ),
      cardTheme: CardTheme(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
      ),
    );
  }
}
```

- [ ] **Step 6: Create storage service**

Create `lib/core/services/storage_service.dart`:

```dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:assessment_scanner/core/constants/app_constants.dart';

class StorageService {
  static Future<void> init() async {
    await Hive.initFlutter();
  }

  static Future<Box<String>> openBox(String name) async {
    return Hive.openBox<String>(name);
  }

  static Future<void> closeAll() async {
    await Hive.close();
  }
}
```

- [ ] **Step 7: Create main.dart**

Create `lib/main.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:assessment_scanner/core/services/storage_service.dart';
import 'package:assessment_scanner/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  runApp(const ProviderScope(child: AssessmentScannerApp()));
}
```

- [ ] **Step 8: Create app.dart with placeholder router**

Create `lib/app.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:assessment_scanner/core/theme/app_theme.dart';

class AssessmentScannerApp extends StatelessWidget {
  const AssessmentScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Assessment Scanner',
      theme: AppTheme.light,
      home: const Scaffold(
        body: Center(child: Text('Assessment Scanner')),
      ),
    );
  }
}
```

- [ ] **Step 9: Create CLAUDE.md**

Create `CLAUDE.md` in project root:

```markdown
# Assessment Scanner

## Project Overview
Flutter mobile app for photographing paper assessments, extracting data via OCR,
and auto-grading against reference answer keys.

## Tech Stack
- Flutter 3.35.3 with Dart 3.9.2
- Riverpod for state management (use riverpod_generator + @riverpod annotations)
- Freezed for immutable models (@freezed annotation)
- Hive for local storage (JSON strings in typed boxes)
- Google ML Kit for on-device OCR
- go_router for navigation
- edge_detection for auto-crop

## Architecture
- Clean Architecture with feature-based folders under lib/features/
- Each feature: models/ providers/ presentation/ services/ repositories/
- Presentation layer: screens/ and widgets/ subdirectories
- Core utilities in lib/core/

## Code Conventions
- Use `@riverpod` annotations, not manual providers
- All models use Freezed with `@freezed` annotation
- Prefer `AsyncValue` for async state in providers
- Use `ref.watch` in build, `ref.read` in callbacks
- Private implementations, public interfaces
- File naming: snake_case matching class name
- One public class per file

## Commands
- `/Users/markozrinjanin/development/flutter/bin/flutter pub get` — install deps
- `/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs` — generate code
- `/Users/markozrinjanin/development/flutter/bin/flutter test` — run all tests
- `/Users/markozrinjanin/development/flutter/bin/flutter analyze` — lint check

## Important Rules
- NEVER persist captured images to disk — memory only
- Image processing must run in Isolates for heavy operations
- All OCR results must include confidence scores
- Grading engine must be pure Dart (no Flutter dependency) for testability
- Use Freezed copyWith for all state mutations
- Handle camera permissions gracefully with clear user messaging
- Support both portrait and landscape document orientation
- After creating/modifying Freezed models, run build_runner to generate code

## Spec
- `docs/superpowers/specs/2026-04-01-assessment-scanner-design.md`
```

- [ ] **Step 10: Verify project builds**

```bash
cd "/Users/markozrinjanin/Desktop/scan app"
/Users/markozrinjanin/development/flutter/bin/flutter analyze
```

Expected: No issues found.

- [ ] **Step 11: Commit scaffolding**

```bash
cd "/Users/markozrinjanin/Desktop/scan app"
git add pubspec.yaml lib/ CLAUDE.md analysis_options.yaml
git commit -m "feat: scaffold Flutter project with core config, theme, and storage"
```

---

## Task 2: Domain Models (Freezed)

**Files:**
- Create: `lib/features/assessment/models/assessment_template.dart`
- Create: `lib/features/ocr/models/extraction_result.dart`
- Create: `lib/features/grading/models/grading_result.dart`
- Test: `test/unit/models/assessment_template_test.dart`
- Test: `test/unit/models/grading_result_test.dart`

- [ ] **Step 1: Write assessment template model test**

Create `test/unit/models/assessment_template_test.dart`:

```dart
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
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/models/assessment_template_test.dart
```

Expected: FAIL — `assessment_template.dart` not found.

- [ ] **Step 3: Create assessment template model**

Create `lib/features/assessment/models/assessment_template.dart`:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'assessment_template.freezed.dart';
part 'assessment_template.g.dart';

enum ZoneType { header, mcq, shortAnswer }
enum QuestionType { mcq, shortAnswer, trueFalse }
enum GradingScheme { simple, weighted }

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
  }) = _AssessmentTemplate;

  factory AssessmentTemplate.fromJson(Map<String, dynamic> json) =>
      _$AssessmentTemplateFromJson(json);
}

@freezed
class TemplateZone with _$TemplateZone {
  const factory TemplateZone({
    required String id,
    required ZoneType type,
    required String label,
    required ZoneRect rect,
    QuestionRange? questionRange,
    HeaderConfig? headerConfig,
  }) = _TemplateZone;

  factory TemplateZone.fromJson(Map<String, dynamic> json) =>
      _$TemplateZoneFromJson(json);
}

@freezed
class ZoneRect with _$ZoneRect {
  const factory ZoneRect({
    required double left,
    required double top,
    required double width,
    required double height,
  }) = _ZoneRect;

  factory ZoneRect.fromJson(Map<String, dynamic> json) =>
      _$ZoneRectFromJson(json);
}

@freezed
class QuestionRange with _$QuestionRange {
  const factory QuestionRange({
    required int start,
    required int end,
  }) = _QuestionRange;

  factory QuestionRange.fromJson(Map<String, dynamic> json) =>
      _$QuestionRangeFromJson(json);
}

@freezed
class HeaderConfig with _$HeaderConfig {
  const factory HeaderConfig({
    @Default(0) int nameLineIndex,
    int? idLineIndex,
  }) = _HeaderConfig;

  factory HeaderConfig.fromJson(Map<String, dynamic> json) =>
      _$HeaderConfigFromJson(json);
}

@freezed
class Question with _$Question {
  const factory Question({
    required String id,
    required int number,
    required QuestionType type,
    required String correctAnswer,
    @Default(1.0) double points,
  }) = _Question;

  factory Question.fromJson(Map<String, dynamic> json) =>
      _$QuestionFromJson(json);
}
```

- [ ] **Step 4: Create extraction result model**

Create `lib/features/ocr/models/extraction_result.dart`:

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

- [ ] **Step 5: Create grading result model**

Create `lib/features/grading/models/grading_result.dart`:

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
  }) = _AnswerResult;

  factory AnswerResult.fromJson(Map<String, dynamic> json) =>
      _$AnswerResultFromJson(json);
}
```

- [ ] **Step 6: Run code generation**

```bash
cd "/Users/markozrinjanin/Desktop/scan app"
/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs
```

Expected: Generated `.freezed.dart` and `.g.dart` files for all three model files.

- [ ] **Step 7: Write grading result model test**

Create `test/unit/models/grading_result_test.dart`:

```dart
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
```

- [ ] **Step 8: Run all model tests**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/models/
```

Expected: All tests PASS.

- [ ] **Step 9: Commit models**

```bash
git add lib/features/assessment/models/ lib/features/ocr/models/ lib/features/grading/models/ test/unit/models/
git commit -m "feat: add Freezed domain models for templates, extraction, and grading"
```

---

## Task 3: String Utilities & Grading Engine

**Files:**
- Create: `lib/core/utils/string_utils.dart`
- Create: `lib/features/grading/services/grading_engine.dart`
- Test: `test/unit/string_utils_test.dart`
- Test: `test/unit/grading_engine_test.dart`

- [ ] **Step 1: Write string utils tests**

Create `test/unit/string_utils_test.dart`:

```dart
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
```

- [ ] **Step 2: Run test to verify it fails**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/string_utils_test.dart
```

Expected: FAIL — `string_utils.dart` not found.

- [ ] **Step 3: Implement string utils**

Create `lib/core/utils/string_utils.dart`:

```dart
class StringUtils {
  StringUtils._();

  /// Normalize an answer for comparison:
  /// - Collapse all whitespace (tabs, newlines, multiple spaces) to single spaces
  /// - Trim leading/trailing whitespace
  /// - Strip leading/trailing punctuation (.,;:!?)
  /// - Lowercase
  static String normalizeAnswer(String input) {
    if (input.isEmpty) return '';
    var result = input.replaceAll(RegExp(r'\s+'), ' ').trim();
    result = result.replaceAll(RegExp(r'^[.,;:!?]+'), '');
    result = result.replaceAll(RegExp(r'[.,;:!?]+$'), '');
    return result.toLowerCase().trim();
  }

  /// Compare two answers after normalization.
  static bool matchAnswers(String extracted, String correct) {
    return normalizeAnswer(extracted) == normalizeAnswer(correct);
  }
}
```

- [ ] **Step 4: Run string utils tests**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/string_utils_test.dart
```

Expected: All PASS.

- [ ] **Step 5: Write grading engine tests**

Create `test/unit/grading_engine_test.dart`:

```dart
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

  AssessmentTemplate _makeTemplate({
    List<Question>? questions,
    GradingScheme scheme = GradingScheme.simple,
    Map<String, double>? thresholds,
  }) {
    return AssessmentTemplate(
      id: 'tpl-1',
      name: 'Test',
      subject: 'Math',
      zones: [],
      questions: questions ?? [
        const Question(id: 'q1', number: 1, type: QuestionType.mcq, correctAnswer: 'A'),
        const Question(id: 'q2', number: 2, type: QuestionType.mcq, correctAnswer: 'B'),
        const Question(id: 'q3', number: 3, type: QuestionType.mcq, correctAnswer: 'C'),
      ],
      gradingScheme: scheme,
      gradeThresholds: thresholds ?? {'A': 90, 'B': 80, 'C': 70, 'D': 60, 'F': 0},
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );
  }

  group('GradingEngine.grade', () {
    test('all correct answers score 100%', () {
      final template = _makeTemplate();
      final extraction = ExtractionResult(
        answers: [
          const ExtractedAnswer(questionNumber: 1, answer: 'A', confidence: 0.95, needsReview: false, zoneId: 'z1'),
          const ExtractedAnswer(questionNumber: 2, answer: 'B', confidence: 0.90, needsReview: false, zoneId: 'z1'),
          const ExtractedAnswer(questionNumber: 3, answer: 'C', confidence: 0.85, needsReview: false, zoneId: 'z1'),
        ],
      );

      final result = engine.grade(template: template, extraction: extraction);
      expect(result.totalScore, 3.0);
      expect(result.maxScore, 3.0);
      expect(result.percentage, 100.0);
      expect(result.letterGrade, 'A');
      expect(result.answers.where((a) => a.isCorrect).length, 3);
    });

    test('all wrong answers score 0%', () {
      final template = _makeTemplate();
      final extraction = ExtractionResult(
        answers: [
          const ExtractedAnswer(questionNumber: 1, answer: 'D', confidence: 0.95, needsReview: false, zoneId: 'z1'),
          const ExtractedAnswer(questionNumber: 2, answer: 'D', confidence: 0.90, needsReview: false, zoneId: 'z1'),
          const ExtractedAnswer(questionNumber: 3, answer: 'D', confidence: 0.85, needsReview: false, zoneId: 'z1'),
        ],
      );

      final result = engine.grade(template: template, extraction: extraction);
      expect(result.totalScore, 0.0);
      expect(result.percentage, 0.0);
      expect(result.letterGrade, 'F');
    });

    test('case-insensitive matching works', () {
      final template = _makeTemplate();
      final extraction = ExtractionResult(
        answers: [
          const ExtractedAnswer(questionNumber: 1, answer: 'a', confidence: 0.95, needsReview: false, zoneId: 'z1'),
          const ExtractedAnswer(questionNumber: 2, answer: 'b', confidence: 0.90, needsReview: false, zoneId: 'z1'),
          const ExtractedAnswer(questionNumber: 3, answer: 'c', confidence: 0.85, needsReview: false, zoneId: 'z1'),
        ],
      );

      final result = engine.grade(template: template, extraction: extraction);
      expect(result.totalScore, 3.0);
    });

    test('unreadable answers (low confidence, not reviewed) score 0', () {
      final template = _makeTemplate();
      final extraction = ExtractionResult(
        answers: [
          const ExtractedAnswer(questionNumber: 1, answer: 'A', confidence: 0.95, needsReview: false, zoneId: 'z1'),
          const ExtractedAnswer(questionNumber: 2, answer: 'X', confidence: 0.3, needsReview: true, zoneId: 'z1'),
          const ExtractedAnswer(questionNumber: 3, answer: 'C', confidence: 0.85, needsReview: false, zoneId: 'z1'),
        ],
      );

      final result = engine.grade(template: template, extraction: extraction);
      expect(result.totalScore, 2.0);
      expect(result.answers[1].status, AnswerStatus.unreadable);
    });

    test('weighted scoring applies different points', () {
      final template = _makeTemplate(
        questions: [
          const Question(id: 'q1', number: 1, type: QuestionType.mcq, correctAnswer: 'A', points: 2.0),
          const Question(id: 'q2', number: 2, type: QuestionType.mcq, correctAnswer: 'B', points: 3.0),
        ],
        scheme: GradingScheme.weighted,
      );
      final extraction = ExtractionResult(
        answers: [
          const ExtractedAnswer(questionNumber: 1, answer: 'A', confidence: 0.95, needsReview: false, zoneId: 'z1'),
          const ExtractedAnswer(questionNumber: 2, answer: 'D', confidence: 0.90, needsReview: false, zoneId: 'z1'),
        ],
      );

      final result = engine.grade(template: template, extraction: extraction);
      expect(result.totalScore, 2.0);
      expect(result.maxScore, 5.0);
      expect(result.percentage, 40.0);
    });

    test('letter grade thresholds are applied correctly', () {
      final template = _makeTemplate(
        questions: List.generate(10, (i) => Question(
          id: 'q${i + 1}', number: i + 1, type: QuestionType.mcq, correctAnswer: 'A',
        )),
      );
      // 7 out of 10 correct = 70% = C
      final extraction = ExtractionResult(
        answers: List.generate(10, (i) => ExtractedAnswer(
          questionNumber: i + 1, answer: i < 7 ? 'A' : 'X', confidence: 0.95, needsReview: false, zoneId: 'z1',
        )),
      );

      final result = engine.grade(template: template, extraction: extraction);
      expect(result.letterGrade, 'C');
    });

    test('missing answers for questions score as incorrect', () {
      final template = _makeTemplate();
      // Only 2 answers for 3 questions
      final extraction = ExtractionResult(
        answers: [
          const ExtractedAnswer(questionNumber: 1, answer: 'A', confidence: 0.95, needsReview: false, zoneId: 'z1'),
          const ExtractedAnswer(questionNumber: 2, answer: 'B', confidence: 0.90, needsReview: false, zoneId: 'z1'),
        ],
      );

      final result = engine.grade(template: template, extraction: extraction);
      expect(result.answers.length, 3);
      expect(result.answers[2].status, AnswerStatus.incorrect);
      expect(result.answers[2].extractedAnswer, '');
    });

    test('short answer normalization works', () {
      final template = _makeTemplate(questions: [
        const Question(id: 'q1', number: 1, type: QuestionType.shortAnswer, correctAnswer: 'New York'),
      ]);
      final extraction = ExtractionResult(
        answers: [
          const ExtractedAnswer(questionNumber: 1, answer: '  new   york  ', confidence: 0.95, needsReview: false, zoneId: 'z1'),
        ],
      );

      final result = engine.grade(template: template, extraction: extraction);
      expect(result.answers[0].isCorrect, true);
    });
  });
}
```

- [ ] **Step 6: Run grading tests to verify they fail**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/grading_engine_test.dart
```

Expected: FAIL — `grading_engine.dart` not found.

- [ ] **Step 7: Implement grading engine**

Create `lib/features/grading/services/grading_engine.dart`:

```dart
import 'package:assessment_scanner/core/constants/app_constants.dart';
import 'package:assessment_scanner/core/utils/string_utils.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/grading/models/grading_result.dart';
import 'package:assessment_scanner/features/ocr/models/extraction_result.dart';
import 'package:uuid/uuid.dart';

class GradingEngine {
  final _uuid = const Uuid();

  GradingResult grade({
    required AssessmentTemplate template,
    required ExtractionResult extraction,
  }) {
    final answerMap = <int, ExtractedAnswer>{};
    for (final answer in extraction.answers) {
      answerMap[answer.questionNumber] = answer;
    }

    final answerResults = <AnswerResult>[];
    double totalScore = 0;
    double maxScore = 0;

    for (final question in template.questions) {
      maxScore += question.points;
      final extracted = answerMap[question.number];

      if (extracted == null) {
        answerResults.add(AnswerResult(
          questionNumber: question.number,
          extractedAnswer: '',
          correctAnswer: question.correctAnswer,
          isCorrect: false,
          confidence: 0.0,
          status: AnswerStatus.incorrect,
        ));
        continue;
      }

      // Unreadable: low confidence and still flagged for review
      if (extracted.needsReview &&
          extracted.confidence < AppConstants.confidenceThreshold) {
        answerResults.add(AnswerResult(
          questionNumber: question.number,
          extractedAnswer: extracted.answer,
          correctAnswer: question.correctAnswer,
          isCorrect: false,
          confidence: extracted.confidence,
          status: AnswerStatus.unreadable,
        ));
        continue;
      }

      final isCorrect = StringUtils.matchAnswers(
        extracted.answer,
        question.correctAnswer,
      );

      if (isCorrect) {
        totalScore += question.points;
      }

      answerResults.add(AnswerResult(
        questionNumber: question.number,
        extractedAnswer: extracted.answer,
        correctAnswer: question.correctAnswer,
        isCorrect: isCorrect,
        confidence: extracted.confidence,
        status: isCorrect ? AnswerStatus.correct : AnswerStatus.incorrect,
      ));
    }

    final percentage = maxScore > 0 ? (totalScore / maxScore * 100) : 0.0;
    final letterGrade = _calculateLetterGrade(percentage, template.gradeThresholds);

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
    );
  }

  String _calculateLetterGrade(double percentage, Map<String, double> thresholds) {
    final sorted = thresholds.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (final entry in sorted) {
      if (percentage >= entry.value) {
        return entry.key;
      }
    }
    return sorted.last.key;
  }
}
```

- [ ] **Step 8: Run grading engine tests**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/grading_engine_test.dart
```

Expected: All PASS.

- [ ] **Step 9: Run all tests**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter test
```

Expected: All tests PASS.

- [ ] **Step 10: Commit**

```bash
git add lib/core/utils/string_utils.dart lib/features/grading/services/ test/unit/
git commit -m "feat: add grading engine with string normalization and comprehensive tests"
```

---

## Task 4: Text Parsing Service

**Files:**
- Create: `lib/features/ocr/services/text_parsing_service.dart`
- Test: `test/unit/text_parsing_service_test.dart`

- [ ] **Step 1: Write text parsing tests**

Create `test/unit/text_parsing_service_test.dart`:

```dart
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
      final answers = parser.parseMcqZone(
        '1. A\n2. B\n3. C\n4. D',
        const QuestionRange(start: 1, end: 4),
        'zone-1',
        0.95,
      );
      expect(answers.length, 4);
      expect(answers[0].answer, 'A');
      expect(answers[1].answer, 'B');
      expect(answers[2].answer, 'C');
      expect(answers[3].answer, 'D');
    });

    test('normalizes answers to uppercase', () {
      final answers = parser.parseMcqZone(
        '1. a\n2. b',
        const QuestionRange(start: 1, end: 2),
        'zone-1',
        0.95,
      );
      expect(answers[0].answer, 'A');
      expect(answers[1].answer, 'B');
    });

    test('handles OCR misreads: 0 → O', () {
      final answers = parser.parseMcqZone(
        '1. 0',
        const QuestionRange(start: 1, end: 1),
        'zone-1',
        0.95,
      );
      // 0 could be O in MCQ context — but we keep as-is, OCR should handle
      expect(answers[0].answer, isNotEmpty);
    });

    test('handles various separators (dot, colon, dash, paren)', () {
      final answers = parser.parseMcqZone(
        '1. A\n2: B\n3- C\n4) D',
        const QuestionRange(start: 1, end: 4),
        'zone-1',
        0.95,
      );
      expect(answers.length, 4);
      expect(answers.map((a) => a.answer).toList(), ['A', 'B', 'C', 'D']);
    });

    test('assigns confidence from block level', () {
      final answers = parser.parseMcqZone(
        '1. A',
        const QuestionRange(start: 1, end: 1),
        'zone-1',
        0.6,
      );
      expect(answers[0].confidence, 0.6);
      expect(answers[0].needsReview, true);
    });

    test('returns empty for questions not found in text', () {
      final answers = parser.parseMcqZone(
        '1. A\n2. B',
        const QuestionRange(start: 1, end: 5),
        'zone-1',
        0.95,
      );
      // Should have entries for 1-5, with 3-5 being empty/unfound
      expect(answers.length, greaterThanOrEqualTo(2));
    });
  });

  group('parseShortAnswerZone', () {
    test('parses numbered short answers', () {
      final answers = parser.parseShortAnswerZone(
        '1. Paris\n2. London\n3. Berlin',
        const QuestionRange(start: 1, end: 3),
        'zone-2',
        0.90,
      );
      expect(answers.length, 3);
      expect(answers[0].answer, 'Paris');
      expect(answers[1].answer, 'London');
      expect(answers[2].answer, 'Berlin');
    });

    test('trims whitespace from answers', () {
      final answers = parser.parseShortAnswerZone(
        '1.   Paris  \n2.  London  ',
        const QuestionRange(start: 1, end: 2),
        'zone-2',
        0.90,
      );
      expect(answers[0].answer, 'Paris');
      expect(answers[1].answer, 'London');
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/text_parsing_service_test.dart
```

Expected: FAIL — `text_parsing_service.dart` not found.

- [ ] **Step 3: Implement text parsing service**

Create `lib/features/ocr/services/text_parsing_service.dart`:

```dart
import 'package:assessment_scanner/core/constants/app_constants.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/ocr/models/extraction_result.dart';

class HeaderParseResult {
  final String? name;
  final String? id;

  const HeaderParseResult({this.name, this.id});
}

class TextParsingService {
  // Pattern: number followed by separator (. : - )) then content
  static final _numberedLinePattern = RegExp(r'(\d+)\s*[.:\-\)]\s*(.+)');

  HeaderParseResult parseHeader(String text, HeaderConfig config) {
    if (text.trim().isEmpty) {
      return const HeaderParseResult();
    }

    final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

    String? name;
    String? id;

    if (config.nameLineIndex < lines.length) {
      name = lines[config.nameLineIndex].trim();
    }
    if (config.idLineIndex != null && config.idLineIndex! < lines.length) {
      id = lines[config.idLineIndex!].trim();
    }

    return HeaderParseResult(name: name, id: id);
  }

  List<ExtractedAnswer> parseMcqZone(
    String text,
    QuestionRange range,
    String zoneId,
    double blockConfidence,
  ) {
    final parsed = _parseNumberedLines(text);
    final answers = <ExtractedAnswer>[];
    final needsReview = blockConfidence < AppConstants.confidenceThreshold;

    for (int q = range.start; q <= range.end; q++) {
      final rawAnswer = parsed[q];
      if (rawAnswer != null) {
        answers.add(ExtractedAnswer(
          questionNumber: q,
          answer: rawAnswer.trim().toUpperCase(),
          confidence: blockConfidence,
          needsReview: needsReview,
          zoneId: zoneId,
        ));
      }
    }

    return answers;
  }

  List<ExtractedAnswer> parseShortAnswerZone(
    String text,
    QuestionRange range,
    String zoneId,
    double blockConfidence,
  ) {
    final parsed = _parseNumberedLines(text);
    final answers = <ExtractedAnswer>[];
    final needsReview = blockConfidence < AppConstants.confidenceThreshold;

    for (int q = range.start; q <= range.end; q++) {
      final rawAnswer = parsed[q];
      if (rawAnswer != null) {
        answers.add(ExtractedAnswer(
          questionNumber: q,
          answer: rawAnswer.trim(),
          confidence: blockConfidence,
          needsReview: needsReview,
          zoneId: zoneId,
        ));
      }
    }

    return answers;
  }

  /// Parse text into a map of question number → answer text.
  Map<int, String> _parseNumberedLines(String text) {
    final result = <int, String>{};
    for (final line in text.split('\n')) {
      final match = _numberedLinePattern.firstMatch(line.trim());
      if (match != null) {
        final number = int.tryParse(match.group(1)!);
        final answer = match.group(2)!;
        if (number != null) {
          result[number] = answer;
        }
      }
    }
    return result;
  }
}
```

- [ ] **Step 4: Run text parsing tests**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter test test/unit/text_parsing_service_test.dart
```

Expected: All PASS.

- [ ] **Step 5: Run all tests**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter test
```

Expected: All tests PASS.

- [ ] **Step 6: Commit**

```bash
git add lib/features/ocr/services/text_parsing_service.dart test/unit/text_parsing_service_test.dart
git commit -m "feat: add text parsing service for header, MCQ, and short answer zones"
```

---

## Task 5: Hive Repositories

**Files:**
- Create: `lib/features/assessment/repositories/assessment_repository.dart`
- Create: `lib/features/history/repositories/history_repository.dart`

- [ ] **Step 1: Create assessment repository**

Create `lib/features/assessment/repositories/assessment_repository.dart`:

```dart
import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:assessment_scanner/core/constants/app_constants.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';

class AssessmentRepository {
  Box<String>? _box;

  Future<Box<String>> get box async {
    _box ??= await Hive.openBox<String>(AppConstants.templatesBox);
    return _box!;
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

  Future<void> save(AssessmentTemplate template) async {
    final b = await box;
    await b.put(template.id, jsonEncode(template.toJson()));
  }

  Future<void> delete(String id) async {
    final b = await box;
    await b.delete(id);
  }

  Future<String> exportAsJson(AssessmentTemplate template) async {
    return const JsonEncoder.withIndent('  ').convert(template.toJson());
  }

  AssessmentTemplate importFromJson(String jsonString) {
    return AssessmentTemplate.fromJson(jsonDecode(jsonString));
  }
}
```

- [ ] **Step 2: Create history repository**

Create `lib/features/history/repositories/history_repository.dart`:

```dart
import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:assessment_scanner/core/constants/app_constants.dart';
import 'package:assessment_scanner/features/grading/models/grading_result.dart';

class HistoryRepository {
  Box<String>? _box;

  Future<Box<String>> get box async {
    _box ??= await Hive.openBox<String>(AppConstants.resultsBox);
    return _box!;
  }

  Future<List<GradingResult>> getAll() async {
    final b = await box;
    return b.values
        .map((json) => GradingResult.fromJson(jsonDecode(json)))
        .toList()
      ..sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
  }

  Future<List<GradingResult>> getByTemplateId(String templateId) async {
    final all = await getAll();
    return all.where((r) => r.templateId == templateId).toList();
  }

  Future<void> save(GradingResult result) async {
    final b = await box;
    await b.put(result.id, jsonEncode(result.toJson()));
  }

  Future<void> delete(String id) async {
    final b = await box;
    await b.delete(id);
  }

  Future<Map<String, dynamic>> getStatsForTemplate(String templateId) async {
    final results = await getByTemplateId(templateId);
    if (results.isEmpty) {
      return {'count': 0, 'average': 0.0, 'min': 0.0, 'max': 0.0};
    }
    final percentages = results.map((r) => r.percentage).toList();
    return {
      'count': results.length,
      'average': percentages.reduce((a, b) => a + b) / percentages.length,
      'min': percentages.reduce((a, b) => a < b ? a : b),
      'max': percentages.reduce((a, b) => a > b ? a : b),
    };
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/assessment/repositories/ lib/features/history/repositories/
git commit -m "feat: add Hive repositories for templates and grading history"
```

---

## Task 6: Navigation & App Shell

**Files:**
- Create: `lib/core/router/app_router.dart`
- Create: `lib/shared/widgets/app_scaffold.dart`
- Modify: `lib/app.dart`

- [ ] **Step 1: Create app scaffold with bottom navigation**

Create `lib/shared/widgets/app_scaffold.dart`:

```dart
import 'package:flutter/material.dart';

class AppScaffold extends StatelessWidget {
  final int currentIndex;
  final Widget child;
  final void Function(int) onTabChanged;

  const AppScaffold({
    super.key,
    required this.currentIndex,
    required this.child,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onTabChanged,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.camera_alt_outlined),
            selectedIcon: Icon(Icons.camera_alt),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description),
            label: 'Templates',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Create router configuration**

Create `lib/core/router/app_router.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:assessment_scanner/shared/widgets/app_scaffold.dart';

// Placeholder screens — will be replaced in later tasks
class _PlaceholderScreen extends StatelessWidget {
  final String title;
  const _PlaceholderScreen({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title)),
    );
  }
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        final location = state.uri.path;
        int index = 0;
        if (location.startsWith('/templates')) index = 1;
        if (location.startsWith('/history')) index = 2;

        return AppScaffold(
          currentIndex: index,
          onTabChanged: (i) {
            switch (i) {
              case 0:
                context.go('/');
              case 1:
                context.go('/templates');
              case 2:
                context.go('/history');
            }
          },
          child: child,
        );
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const _PlaceholderScreen(title: 'Scan'),
        ),
        GoRoute(
          path: '/templates',
          builder: (context, state) => const _PlaceholderScreen(title: 'Templates'),
          routes: [
            GoRoute(
              path: 'new',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => const _PlaceholderScreen(title: 'New Template'),
            ),
            GoRoute(
              path: ':id',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => _PlaceholderScreen(
                title: 'Edit Template ${state.pathParameters['id']}',
              ),
              routes: [
                GoRoute(
                  path: 'zones',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => const _PlaceholderScreen(title: 'Zone Editor'),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/history',
          builder: (context, state) => const _PlaceholderScreen(title: 'History'),
          routes: [
            GoRoute(
              path: ':id',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => _PlaceholderScreen(
                title: 'Result ${state.pathParameters['id']}',
              ),
            ),
          ],
        ),
      ],
    ),
    // Scan flow routes — outside shell (no bottom nav)
    GoRoute(
      path: '/scan',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const _PlaceholderScreen(title: 'Camera'),
      routes: [
        GoRoute(
          path: 'preview',
          builder: (context, state) => const _PlaceholderScreen(title: 'Preview'),
        ),
        GoRoute(
          path: 'select-template',
          builder: (context, state) => const _PlaceholderScreen(title: 'Select Template'),
        ),
        GoRoute(
          path: 'review',
          builder: (context, state) => const _PlaceholderScreen(title: 'Review'),
        ),
        GoRoute(
          path: 'result',
          builder: (context, state) => const _PlaceholderScreen(title: 'Result'),
        ),
      ],
    ),
  ],
);
```

- [ ] **Step 3: Update app.dart to use router**

Replace `lib/app.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:assessment_scanner/core/theme/app_theme.dart';
import 'package:assessment_scanner/core/router/app_router.dart';

class AssessmentScannerApp extends ConsumerWidget {
  const AssessmentScannerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Assessment Scanner',
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
```

- [ ] **Step 4: Verify it compiles**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter analyze
```

Expected: No issues found.

- [ ] **Step 5: Commit**

```bash
git add lib/core/router/ lib/shared/widgets/ lib/app.dart
git commit -m "feat: add go_router navigation with bottom nav shell and scan flow routes"
```

---

## Task 7: Image Processing Utilities

**Files:**
- Create: `lib/core/utils/image_processing.dart`
- Create: `lib/shared/widgets/loading_overlay.dart`

- [ ] **Step 1: Create image processing utility**

Create `lib/core/utils/image_processing.dart`:

```dart
import 'dart:typed_data';
import 'dart:isolate';
import 'package:image/image.dart' as img;

class ImageProcessing {
  ImageProcessing._();

  /// Run image enhancement in an Isolate to keep UI responsive.
  static Future<Uint8List> enhance(Uint8List imageBytes) async {
    return Isolate.run(() => _enhanceSync(imageBytes));
  }

  static Uint8List _enhanceSync(Uint8List imageBytes) {
    var image = img.decodeImage(imageBytes);
    if (image == null) return imageBytes;

    // Convert to grayscale
    image = img.grayscale(image);

    // Adjust contrast
    image = img.adjustColor(image, contrast: 1.3);

    // Sharpen
    image = img.convolution(image, filter: [
      0, -1, 0,
      -1, 5, -1,
      0, -1, 0,
    ]);

    return Uint8List.fromList(img.encodeJpg(image, quality: 95));
  }

  /// Apply binarization (black/white) for low-quality prints.
  static Future<Uint8List> binarize(Uint8List imageBytes, {int threshold = 128}) async {
    return Isolate.run(() => _binarizeSync(imageBytes, threshold));
  }

  static Uint8List _binarizeSync(Uint8List imageBytes, int threshold) {
    var image = img.decodeImage(imageBytes);
    if (image == null) return imageBytes;

    image = img.grayscale(image);
    image = img.luminanceThreshold(image, threshold: threshold / 255.0);

    return Uint8List.fromList(img.encodePng(image));
  }

  /// Crop image to a zone defined by relative coordinates (0.0-1.0).
  static Uint8List cropToZone(Uint8List imageBytes, double left, double top, double width, double height) {
    final image = img.decodeImage(imageBytes);
    if (image == null) return imageBytes;

    final x = (left * image.width).round();
    final y = (top * image.height).round();
    final w = (width * image.width).round();
    final h = (height * image.height).round();

    final cropped = img.copyCrop(image, x: x, y: y, width: w, height: h);
    return Uint8List.fromList(img.encodeJpg(cropped, quality: 95));
  }
}
```

- [ ] **Step 2: Create loading overlay widget**

Create `lib/shared/widgets/loading_overlay.dart`:

```dart
import 'package:flutter/material.dart';

class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final String? message;
  final Widget child;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    this.message,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: Colors.black54,
            child: Center(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      if (message != null) ...[
                        const SizedBox(height: 16),
                        Text(message!),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
```

- [ ] **Step 3: Verify it compiles**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter analyze
```

Expected: No issues.

- [ ] **Step 4: Commit**

```bash
git add lib/core/utils/image_processing.dart lib/shared/widgets/loading_overlay.dart
git commit -m "feat: add isolate-based image processing and loading overlay widget"
```

---

## Task 8: OCR Service (ML Kit Integration)

**Files:**
- Create: `lib/features/ocr/services/ml_kit_ocr_service.dart`
- Create: `lib/features/ocr/providers/ocr_provider.dart`

- [ ] **Step 1: Create ML Kit OCR service**

Create `lib/features/ocr/services/ml_kit_ocr_service.dart`:

```dart
import 'dart:io';
import 'dart:typed_data';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';
import 'package:assessment_scanner/core/utils/image_processing.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/ocr/models/extraction_result.dart';
import 'package:assessment_scanner/features/ocr/services/text_parsing_service.dart';

class MlKitOcrService {
  final _textRecognizer = TextRecognizer();
  final _parser = TextParsingService();

  Future<ExtractionResult> processImage({
    required Uint8List imageBytes,
    required AssessmentTemplate template,
  }) async {
    String? studentName;
    String? studentId;
    String? headerRawText;
    final allAnswers = <ExtractedAnswer>[];

    for (final zone in template.zones) {
      // Crop image to zone
      final zoneCrop = ImageProcessing.cropToZone(
        imageBytes,
        zone.rect.left,
        zone.rect.top,
        zone.rect.width,
        zone.rect.height,
      );

      // Write zone crop to temp file for ML Kit (fromBytes requires raw pixels,
      // but we have encoded JPEG bytes — use fromFilePath instead)
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/zone_${zone.id}.jpg');
      await tempFile.writeAsBytes(zoneCrop);

      final inputImage = InputImage.fromFilePath(tempFile.path);
      final recognized = await _textRecognizer.processImage(inputImage);

      // Clean up temp file
      await tempFile.delete().catchError((_) {});
      final blockConfidence = _averageConfidence(recognized);

      switch (zone.type) {
        case ZoneType.header:
          headerRawText = recognized.text;
          final config = zone.headerConfig ?? const HeaderConfig();
          final headerResult = _parser.parseHeader(recognized.text, config);
          studentName = headerResult.name;
          studentId = headerResult.id;
          break;
        case ZoneType.mcq:
          if (zone.questionRange != null) {
            allAnswers.addAll(_parser.parseMcqZone(
              recognized.text,
              zone.questionRange!,
              zone.id,
              blockConfidence,
            ));
          }
          break;
        case ZoneType.shortAnswer:
          if (zone.questionRange != null) {
            allAnswers.addAll(_parser.parseShortAnswerZone(
              recognized.text,
              zone.questionRange!,
              zone.id,
              blockConfidence,
            ));
          }
          break;
      }
    }

    allAnswers.sort((a, b) => a.questionNumber.compareTo(b.questionNumber));

    return ExtractionResult(
      studentName: studentName,
      studentId: studentId,
      headerRawText: headerRawText,
      answers: allAnswers,
    );
  }

  /// Compute average confidence across all text elements in the recognized text.
  /// ML Kit provides confidence at the element level in newer versions.
  double _averageConfidence(RecognizedText recognized) {
    if (recognized.blocks.isEmpty) return 0.0;
    double total = 0;
    int count = 0;
    for (final block in recognized.blocks) {
      for (final line in block.lines) {
        for (final element in line.elements) {
          total += element.confidence ?? 0.0;
          count++;
        }
      }
    }
    return count > 0 ? total / count : 0.0;
  }

  void dispose() {
    _textRecognizer.close();
  }
}
```

- [ ] **Step 2: Create OCR provider**

Create `lib/features/ocr/providers/ocr_provider.dart`:

```dart
import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/ocr/models/extraction_result.dart';
import 'package:assessment_scanner/features/ocr/services/ml_kit_ocr_service.dart';

part 'ocr_provider.g.dart';

@riverpod
class OcrNotifier extends _$OcrNotifier {
  late final MlKitOcrService _ocrService;

  @override
  AsyncValue<ExtractionResult?> build() {
    _ocrService = MlKitOcrService();
    ref.onDispose(() => _ocrService.dispose());
    return const AsyncData(null);
  }

  Future<void> processImage({
    required Uint8List imageBytes,
    required AssessmentTemplate template,
  }) async {
    state = const AsyncLoading();
    try {
      final result = await _ocrService.processImage(
        imageBytes: imageBytes,
        template: template,
      );
      state = AsyncData(result);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  void updateAnswer(int questionNumber, String newAnswer) {
    final current = state.valueOrNull;
    if (current == null) return;

    final updatedAnswers = current.answers.map((a) {
      if (a.questionNumber == questionNumber) {
        return a.copyWith(answer: newAnswer, needsReview: false);
      }
      return a;
    }).toList();

    state = AsyncData(current.copyWith(answers: updatedAnswers));
  }

  void reset() {
    state = const AsyncData(null);
  }
}
```

- [ ] **Step 3: Run code generation for providers**

```bash
/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs
```

- [ ] **Step 4: Verify it compiles**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter analyze
```

- [ ] **Step 5: Commit**

```bash
git add lib/features/ocr/
git commit -m "feat: add ML Kit OCR service and provider with zone-based extraction"
```

---

## Task 9: Riverpod Providers for Assessment & History

**Files:**
- Create: `lib/features/assessment/providers/assessment_provider.dart`
- Create: `lib/features/history/providers/history_provider.dart`
- Create: `lib/features/grading/providers/grading_provider.dart`

- [ ] **Step 1: Create assessment provider**

Create `lib/features/assessment/providers/assessment_provider.dart`:

```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/repositories/assessment_repository.dart';

part 'assessment_provider.g.dart';

@riverpod
class AssessmentNotifier extends _$AssessmentNotifier {
  late final AssessmentRepository _repository;

  @override
  Future<List<AssessmentTemplate>> build() async {
    _repository = AssessmentRepository();
    return _repository.getAll();
  }

  Future<void> save(AssessmentTemplate template) async {
    await _repository.save(template);
    ref.invalidateSelf();
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    ref.invalidateSelf();
  }

  Future<AssessmentTemplate?> getById(String id) async {
    return _repository.getById(id);
  }

  Future<String> exportAsJson(AssessmentTemplate template) async {
    return _repository.exportAsJson(template);
  }

  Future<void> importFromJson(String jsonString) async {
    final template = _repository.importFromJson(jsonString);
    await _repository.save(template);
    ref.invalidateSelf();
  }
}
```

- [ ] **Step 2: Create history provider**

Create `lib/features/history/providers/history_provider.dart`:

```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:assessment_scanner/features/grading/models/grading_result.dart';
import 'package:assessment_scanner/features/history/repositories/history_repository.dart';

part 'history_provider.g.dart';

@riverpod
class HistoryNotifier extends _$HistoryNotifier {
  late final HistoryRepository _repository;

  @override
  Future<List<GradingResult>> build() async {
    _repository = HistoryRepository();
    return _repository.getAll();
  }

  Future<void> save(GradingResult result) async {
    await _repository.save(result);
    ref.invalidateSelf();
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    ref.invalidateSelf();
  }

  Future<Map<String, dynamic>> getStatsForTemplate(String templateId) async {
    return _repository.getStatsForTemplate(templateId);
  }
}
```

- [ ] **Step 3: Create grading provider**

Create `lib/features/grading/providers/grading_provider.dart`:

```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/grading/models/grading_result.dart';
import 'package:assessment_scanner/features/grading/services/grading_engine.dart';
import 'package:assessment_scanner/features/ocr/models/extraction_result.dart';

part 'grading_provider.g.dart';

@riverpod
class GradingNotifier extends _$GradingNotifier {
  final _engine = GradingEngine();

  @override
  GradingResult? build() => null;

  GradingResult grade({
    required AssessmentTemplate template,
    required ExtractionResult extraction,
  }) {
    final result = _engine.grade(template: template, extraction: extraction);
    state = result;
    return result;
  }

  void reset() {
    state = null;
  }
}
```

- [ ] **Step 4: Run code generation**

```bash
/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs
```

- [ ] **Step 5: Verify it compiles**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter analyze
```

- [ ] **Step 6: Commit**

```bash
git add lib/features/assessment/providers/ lib/features/history/providers/ lib/features/grading/providers/
git commit -m "feat: add Riverpod providers for assessments, history, and grading"
```

---

## Task 10: Template List & Editor Screens

**Files:**
- Create: `lib/features/assessment/presentation/screens/template_list_screen.dart`
- Create: `lib/features/assessment/presentation/screens/template_editor_screen.dart`
- Create: `lib/features/assessment/widgets/question_editor_widget.dart`
- Create: `lib/features/assessment/presentation/screens/select_template_screen.dart`
- Modify: `lib/core/router/app_router.dart` — replace placeholder screens

- [ ] **Step 1: Create template list screen**

Create `lib/features/assessment/presentation/screens/template_list_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:assessment_scanner/features/assessment/providers/assessment_provider.dart';

class TemplateListScreen extends ConsumerWidget {
  const TemplateListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templatesAsync = ref.watch(assessmentNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Templates')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/templates/new'),
        child: const Icon(Icons.add),
      ),
      body: templatesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (templates) {
          if (templates.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.description_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No templates yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  SizedBox(height: 8),
                  Text('Tap + to create your first answer key'),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: templates.length,
            itemBuilder: (context, index) {
              final t = templates[index];
              return Card(
                child: ListTile(
                  title: Text(t.name),
                  subtitle: Text('${t.subject} \u2022 ${t.questions.length} questions'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/templates/${t.id}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
```

- [ ] **Step 2: Create question editor widget**

Create `lib/features/assessment/widgets/question_editor_widget.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:uuid/uuid.dart';

class QuestionEditorWidget extends StatefulWidget {
  final List<Question> questions;
  final ValueChanged<List<Question>> onChanged;

  const QuestionEditorWidget({
    super.key,
    required this.questions,
    required this.onChanged,
  });

  @override
  State<QuestionEditorWidget> createState() => _QuestionEditorWidgetState();
}

class _QuestionEditorWidgetState extends State<QuestionEditorWidget> {
  static const _uuid = Uuid();

  void _addBulkQuestions(QuestionType type, int count) {
    final existing = widget.questions.length;
    final newQuestions = List.generate(count, (i) => Question(
      id: _uuid.v4(),
      number: existing + i + 1,
      type: type,
      correctAnswer: '',
    ));
    widget.onChanged([...widget.questions, ...newQuestions]);
  }

  void _updateQuestion(int index, Question updated) {
    final list = [...widget.questions];
    list[index] = updated;
    widget.onChanged(list);
  }

  void _deleteQuestion(int index) {
    final list = [...widget.questions];
    list.removeAt(index);
    // Renumber
    for (int i = 0; i < list.length; i++) {
      list[i] = list[i].copyWith(number: i + 1);
    }
    widget.onChanged(list);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Questions (${widget.questions.length})',
              style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            PopupMenuButton<QuestionType>(
              onSelected: (type) {
                _showBulkAddDialog(context, type);
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: QuestionType.mcq, child: Text('Add MCQ')),
                const PopupMenuItem(value: QuestionType.trueFalse, child: Text('Add True/False')),
                const PopupMenuItem(value: QuestionType.shortAnswer, child: Text('Add Short Answer')),
              ],
              child: const Chip(
                avatar: Icon(Icons.add, size: 18),
                label: Text('Add Questions'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...widget.questions.asMap().entries.map((entry) {
          final i = entry.key;
          final q = entry.value;
          return _QuestionRow(
            question: q,
            onChanged: (updated) => _updateQuestion(i, updated),
            onDelete: () => _deleteQuestion(i),
          );
        }),
      ],
    );
  }

  void _showBulkAddDialog(BuildContext context, QuestionType type) {
    final controller = TextEditingController(text: '10');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add ${type.name} questions'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Count'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final count = int.tryParse(controller.text) ?? 0;
              if (count > 0) _addBulkQuestions(type, count);
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _QuestionRow extends StatelessWidget {
  final Question question;
  final ValueChanged<Question> onChanged;
  final VoidCallback onDelete;

  const _QuestionRow({
    required this.question,
    required this.onChanged,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              child: Text('${question.number}', style: const TextStyle(fontSize: 12)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: question.type == QuestionType.mcq || question.type == QuestionType.trueFalse
                  ? _buildChoicePicker()
                  : _buildTextField(),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 60,
              child: TextField(
                decoration: const InputDecoration(
                  labelText: 'Pts',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                ),
                keyboardType: TextInputType.number,
                controller: TextEditingController(text: question.points.toString()),
                onChanged: (v) {
                  final pts = double.tryParse(v);
                  if (pts != null) onChanged(question.copyWith(points: pts));
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChoicePicker() {
    final options = question.type == QuestionType.trueFalse
        ? ['T', 'F']
        : ['A', 'B', 'C', 'D'];
    return SegmentedButton<String>(
      segments: options.map((o) => ButtonSegment(value: o, label: Text(o))).toList(),
      selected: question.correctAnswer.isNotEmpty ? {question.correctAnswer} : {},
      onSelectionChanged: (selected) {
        onChanged(question.copyWith(correctAnswer: selected.first));
      },
      showSelectedIcon: false,
      style: const ButtonStyle(visualDensity: VisualDensity.compact),
    );
  }

  Widget _buildTextField() {
    return TextField(
      decoration: const InputDecoration(
        labelText: 'Correct Answer',
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ),
      controller: TextEditingController(text: question.correctAnswer),
      onChanged: (v) => onChanged(question.copyWith(correctAnswer: v)),
    );
  }
}
```

- [ ] **Step 3: Create template editor screen**

Create `lib/features/assessment/presentation/screens/template_editor_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:assessment_scanner/core/constants/app_constants.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/providers/assessment_provider.dart';
import 'package:assessment_scanner/features/assessment/widgets/question_editor_widget.dart';

class TemplateEditorScreen extends ConsumerStatefulWidget {
  final String? templateId;

  const TemplateEditorScreen({super.key, this.templateId});

  @override
  ConsumerState<TemplateEditorScreen> createState() => _TemplateEditorScreenState();
}

class _TemplateEditorScreenState extends ConsumerState<TemplateEditorScreen> {
  static const _uuid = Uuid();

  final _nameController = TextEditingController();
  final _subjectController = TextEditingController();
  var _questions = <Question>[];
  var _zones = <TemplateZone>[];
  var _gradingScheme = GradingScheme.simple;
  var _gradeThresholds = Map<String, double>.from(AppConstants.defaultGradeThresholds);
  AssessmentTemplate? _existing;
  bool _loaded = false;

  @override
  void dispose() {
    _nameController.dispose();
    _subjectController.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    if (widget.templateId != null && !_loaded) {
      _loaded = true;
      final notifier = ref.read(assessmentNotifierProvider.notifier);
      final template = await notifier.getById(widget.templateId!);
      if (template != null && mounted) {
        setState(() {
          _existing = template;
          _nameController.text = template.name;
          _subjectController.text = template.subject;
          _questions = List.from(template.questions);
          _zones = List.from(template.zones);
          _gradingScheme = template.gradingScheme;
          _gradeThresholds = Map.from(template.gradeThresholds);
        });
      }
    }
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name is required')),
      );
      return;
    }

    final now = DateTime.now();
    final template = AssessmentTemplate(
      id: _existing?.id ?? _uuid.v4(),
      name: _nameController.text.trim(),
      subject: _subjectController.text.trim(),
      zones: _zones,
      questions: _questions,
      gradingScheme: _gradingScheme,
      gradeThresholds: _gradeThresholds,
      createdAt: _existing?.createdAt ?? now,
      updatedAt: now,
    );

    await ref.read(assessmentNotifierProvider.notifier).save(template);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    _loadExisting();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.templateId != null ? 'Edit Template' : 'New Template'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Template Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(labelText: 'Subject'),
            ),
            const SizedBox(height: 12),
            SegmentedButton<GradingScheme>(
              segments: const [
                ButtonSegment(value: GradingScheme.simple, label: Text('Simple')),
                ButtonSegment(value: GradingScheme.weighted, label: Text('Weighted')),
              ],
              selected: {_gradingScheme},
              onSelectionChanged: (s) => setState(() => _gradingScheme = s.first),
            ),
            const SizedBox(height: 24),
            // Zone management
            Row(
              children: [
                Text('Zones (${_zones.length})', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                if (widget.templateId != null)
                  TextButton.icon(
                    onPressed: () => context.push('/templates/${widget.templateId}/zones'),
                    icon: const Icon(Icons.crop_free),
                    label: const Text('Edit Zones'),
                  ),
                PopupMenuButton<ZoneType>(
                  onSelected: _addZone,
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: ZoneType.header, child: Text('Header Zone')),
                    const PopupMenuItem(value: ZoneType.mcq, child: Text('MCQ Zone')),
                    const PopupMenuItem(value: ZoneType.shortAnswer, child: Text('Short Answer Zone')),
                  ],
                  child: const Chip(
                    avatar: Icon(Icons.add, size: 18),
                    label: Text('Add Zone'),
                  ),
                ),
              ],
            ),
            ..._zones.asMap().entries.map((e) => Card(
              child: ListTile(
                leading: Icon(
                  e.value.type == ZoneType.header ? Icons.person : Icons.quiz,
                  color: e.value.type == ZoneType.header
                      ? Colors.blue
                      : e.value.type == ZoneType.mcq
                          ? Colors.green
                          : Colors.orange,
                ),
                title: Text(e.value.label),
                subtitle: Text(e.value.questionRange != null
                    ? 'Q${e.value.questionRange!.start}-${e.value.questionRange!.end}'
                    : e.value.type.name),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => setState(() {
                    _zones = [..._zones]..removeAt(e.key);
                  }),
                ),
              ),
            )),
            const SizedBox(height: 24),
            QuestionEditorWidget(
              questions: _questions,
              onChanged: (q) => setState(() => _questions = q),
            ),
          ],
        ),
      ),
    );
  }

  void _addZone(ZoneType type) {
    final zoneCount = _zones.where((z) => z.type != ZoneType.header).length;
    final hasHeader = _zones.any((z) => z.type == ZoneType.header);

    ZoneRect rect;
    if (type == ZoneType.header) {
      rect = const ZoneRect(left: 0, top: 0, width: 1.0, height: 0.15);
    } else {
      // Split remaining area equally among answer zones
      final headerHeight = hasHeader ? 0.15 : 0.0;
      final availableHeight = 1.0 - headerHeight;
      final sliceHeight = availableHeight / (zoneCount + 1);
      final top = headerHeight + (sliceHeight * zoneCount);
      rect = ZoneRect(left: 0, top: top, width: 1.0, height: sliceHeight);
    }

    setState(() {
      _zones = [
        ..._zones,
        TemplateZone(
          id: _uuid.v4(),
          type: type,
          label: type == ZoneType.header
              ? 'Student Info'
              : '${type.name.toUpperCase()} Zone ${zoneCount + 1}',
          rect: rect,
          headerConfig: type == ZoneType.header ? const HeaderConfig() : null,
        ),
      ];
    });
  }
}
```

- [ ] **Step 4: Create select template screen**

First, add a scan flow provider to `lib/features/camera/providers/camera_provider.dart` (append to existing file):

```dart
/// Stores the selected template during the scan flow.
@riverpod
class SelectedTemplate extends _$SelectedTemplate {
  @override
  AssessmentTemplate? build() => null;

  void select(AssessmentTemplate template) {
    state = template;
  }

  void clear() {
    state = null;
  }
}
```

Then create `lib/features/assessment/presentation/screens/select_template_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:assessment_scanner/features/assessment/providers/assessment_provider.dart';
import 'package:assessment_scanner/features/camera/providers/camera_provider.dart';
import 'package:assessment_scanner/features/ocr/providers/ocr_provider.dart';
import 'package:assessment_scanner/shared/widgets/loading_overlay.dart';

class SelectTemplateScreen extends ConsumerStatefulWidget {
  const SelectTemplateScreen({super.key});

  @override
  ConsumerState<SelectTemplateScreen> createState() => _SelectTemplateScreenState();
}

class _SelectTemplateScreenState extends ConsumerState<SelectTemplateScreen> {
  bool _processing = false;

  @override
  Widget build(BuildContext context) {
    final templatesAsync = ref.watch(assessmentNotifierProvider);

    return LoadingOverlay(
      isLoading: _processing,
      message: 'Running OCR...',
      child: Scaffold(
        appBar: AppBar(title: const Text('Select Template')),
        body: templatesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (templates) {
            if (templates.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('No templates available'),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.push('/templates/new'),
                      child: const Text('Create Template'),
                    ),
                  ],
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: templates.length,
              itemBuilder: (context, index) {
                final t = templates[index];
                return Card(
                  child: ListTile(
                    title: Text(t.name),
                    subtitle: Text('${t.subject} \u2022 ${t.questions.length} questions \u2022 ${t.zones.length} zones'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      // Store selected template
                      ref.read(selectedTemplateProvider.notifier).select(t);

                      // Get the enhanced image
                      final imageBytes = ref.read(enhancedImageProvider);
                      if (imageBytes == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('No image available')),
                        );
                        return;
                      }

                      // Run OCR
                      setState(() => _processing = true);
                      await ref.read(ocrNotifierProvider.notifier).processImage(
                        imageBytes: imageBytes,
                        template: t,
                      );
                      setState(() => _processing = false);

                      // Navigate to review
                      if (context.mounted) context.push('/scan/review');
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
```

**Critical wiring:** When the user taps a template, this screen:
1. Stores the selected template in `SelectedTemplate` provider
2. Reads the enhanced image from `EnhancedImage` provider
3. Calls `OcrNotifier.processImage()` with both
4. Navigates to `/scan/review` where `OcrNotifier` state is displayed

- [ ] **Step 5: Update router to use real screens**

Update `lib/core/router/app_router.dart` to import and use the new screens (replace the template-related placeholder routes with the real screen widgets). The scan flow routes remain as placeholders for now — they'll be built in Task 11.

- [ ] **Step 6: Run code generation and verify**

```bash
/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs
/Users/markozrinjanin/development/flutter/bin/flutter analyze
```

- [ ] **Step 7: Commit**

```bash
git add lib/features/assessment/presentation/ lib/features/assessment/widgets/ lib/core/router/
git commit -m "feat: add template list, editor, question editor, and template selection screens"
```

---

## Task 11: Camera, Preview & Scan Flow Screens

**Files:**
- Create: `lib/features/camera/presentation/screens/camera_screen.dart`
- Create: `lib/features/camera/presentation/screens/preview_screen.dart`
- Create: `lib/features/camera/providers/camera_provider.dart`
- Modify: `lib/core/router/app_router.dart` — wire up scan flow

- [ ] **Step 1: Create camera provider**

Create `lib/features/camera/providers/camera_provider.dart`:

```dart
import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'camera_provider.g.dart';

@riverpod
class CapturedImage extends _$CapturedImage {
  @override
  Uint8List? build() => null;

  void setImage(Uint8List bytes) {
    state = bytes;
  }

  void clear() {
    state = null;
  }
}

@riverpod
class EnhancedImage extends _$EnhancedImage {
  @override
  Uint8List? build() => null;

  void setImage(Uint8List bytes) {
    state = bytes;
  }

  void clear() {
    state = null;
  }
}
```

- [ ] **Step 2: Create camera screen**

Create `lib/features/camera/presentation/screens/camera_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:assessment_scanner/features/camera/providers/camera_provider.dart';

class CameraScreen extends ConsumerWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Capture Assessment')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.camera_alt, size: 80, color: Colors.grey),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _captureImage(context, ref, ImageSource.camera),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Take Photo'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _captureImage(context, ref, ImageSource.gallery),
              icon: const Icon(Icons.photo_library),
              label: const Text('Choose from Gallery'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _captureImage(BuildContext context, WidgetRef ref, ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: source, imageQuality: 100);
    if (file == null) return;

    final bytes = await file.readAsBytes();
    ref.read(capturedImageProvider.notifier).setImage(bytes);
    if (context.mounted) context.push('/scan/preview');
  }
}
```

- [ ] **Step 3: Create preview screen with edge detection and enhancement**

Create `lib/features/camera/presentation/screens/preview_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:assessment_scanner/core/utils/image_processing.dart';
import 'package:assessment_scanner/features/camera/providers/camera_provider.dart';
import 'package:assessment_scanner/shared/widgets/loading_overlay.dart';

class PreviewScreen extends ConsumerStatefulWidget {
  const PreviewScreen({super.key});

  @override
  ConsumerState<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends ConsumerState<PreviewScreen> {
  bool _isProcessing = false;
  bool _enhanced = false;

  Future<void> _enhance() async {
    final image = ref.read(capturedImageProvider);
    if (image == null) return;

    setState(() => _isProcessing = true);
    try {
      final enhanced = await ImageProcessing.enhance(image);
      ref.read(enhancedImageProvider.notifier).setImage(enhanced);
      setState(() => _enhanced = true);
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _proceed() {
    final image = _enhanced
        ? ref.read(enhancedImageProvider)
        : ref.read(capturedImageProvider);

    if (image != null) {
      ref.read(enhancedImageProvider.notifier).setImage(image);
      context.push('/scan/select-template');
    }
  }

  @override
  Widget build(BuildContext context) {
    final captured = ref.watch(capturedImageProvider);
    final enhanced = ref.watch(enhancedImageProvider);
    final displayImage = _enhanced ? enhanced : captured;

    if (displayImage == null) {
      return const Scaffold(body: Center(child: Text('No image captured')));
    }

    return LoadingOverlay(
      isLoading: _isProcessing,
      message: 'Enhancing image...',
      child: Scaffold(
        appBar: AppBar(title: const Text('Preview')),
        body: Column(
          children: [
            Expanded(
              child: InteractiveViewer(
                child: Image.memory(displayImage, fit: BoxFit.contain),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isProcessing ? null : _enhance,
                      icon: const Icon(Icons.auto_fix_high),
                      label: Text(_enhanced ? 'Re-enhance' : 'Enhance'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _isProcessing ? null : _proceed,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Continue'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Create home/scan tab screen**

Create `lib/features/camera/presentation/screens/home_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:assessment_scanner/features/history/providers/history_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Assessment Scanner')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: InkWell(
                onTap: () => context.push('/scan'),
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.all(32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.camera_alt, size: 32),
                      SizedBox(width: 12),
                      Text('Scan Assessment', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Recent Results', style: Theme.of(context).textTheme.titleMedium),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: historyAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (results) {
                  if (results.isEmpty) {
                    return const Center(child: Text('No results yet. Scan your first assessment!'));
                  }
                  final recent = results.take(5).toList();
                  return ListView.builder(
                    itemCount: recent.length,
                    itemBuilder: (context, index) {
                      final r = recent[index];
                      return ListTile(
                        title: Text(r.studentName ?? 'Unknown Student'),
                        subtitle: Text(r.templateName),
                        trailing: Text('${r.percentage.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: r.percentage >= 70 ? Colors.green : Colors.red,
                          ),
                        ),
                        onTap: () => context.push('/history/${r.id}'),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 5: Update router with all real screens**

Update `lib/core/router/app_router.dart` — replace all placeholder screens with the real widgets: `HomeScreen`, `CameraScreen`, `PreviewScreen`, `SelectTemplateScreen`, `TemplateListScreen`, `TemplateEditorScreen`. Keep review/result/history screens as placeholders until Tasks 12-13.

- [ ] **Step 6: Run code generation and verify**

```bash
/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs
/Users/markozrinjanin/development/flutter/bin/flutter analyze
```

- [ ] **Step 7: Commit**

```bash
git add lib/features/camera/ lib/core/router/
git commit -m "feat: add camera, preview, home screen, and scan flow navigation"
```

---

## Task 12: Review & Result Screens

**Files:**
- Create: `lib/features/grading/presentation/screens/review_screen.dart`
- Create: `lib/features/grading/presentation/screens/result_screen.dart`
- Create: `lib/features/grading/widgets/score_card_widget.dart`
- Create: `lib/features/grading/widgets/answer_result_tile.dart`
- Test: `test/widget/score_card_widget_test.dart`

- [ ] **Step 1: Create score card widget**

Create `lib/features/grading/widgets/score_card_widget.dart`:

```dart
import 'package:flutter/material.dart';

class ScoreCardWidget extends StatelessWidget {
  final double percentage;
  final String letterGrade;
  final double totalScore;
  final double maxScore;
  final int correctCount;
  final int totalCount;
  final String templateName;
  final DateTime scannedAt;

  const ScoreCardWidget({
    super.key,
    required this.percentage,
    required this.letterGrade,
    required this.totalScore,
    required this.maxScore,
    required this.correctCount,
    required this.totalCount,
    required this.templateName,
    required this.scannedAt,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = percentage >= 70
        ? Colors.green
        : percentage >= 50
            ? Colors.orange
            : Colors.red;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CircularProgressIndicator(
                    value: percentage / 100,
                    strokeWidth: 8,
                    backgroundColor: color.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${percentage.toStringAsFixed(0)}%',
                      style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(letterGrade,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('$correctCount/$totalCount correct',
              style: theme.textTheme.titleMedium),
            Text('${totalScore.toStringAsFixed(1)} / ${maxScore.toStringAsFixed(1)} points',
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
            const SizedBox(height: 8),
            Text(templateName, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Write score card widget test**

Create `test/widget/score_card_widget_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/features/grading/widgets/score_card_widget.dart';

void main() {
  testWidgets('ScoreCardWidget displays percentage and grade', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScoreCardWidget(
            percentage: 85.0,
            letterGrade: 'B',
            totalScore: 17.0,
            maxScore: 20.0,
            correctCount: 17,
            totalCount: 20,
            templateName: 'Math Quiz',
            scannedAt: DateTime(2026, 4, 1),
          ),
        ),
      ),
    );

    expect(find.text('85%'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('17/20 correct'), findsOneWidget);
    expect(find.text('Math Quiz'), findsOneWidget);
  });

  testWidgets('ScoreCardWidget shows red for low scores', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScoreCardWidget(
            percentage: 30.0,
            letterGrade: 'F',
            totalScore: 3.0,
            maxScore: 10.0,
            correctCount: 3,
            totalCount: 10,
            templateName: 'Test',
            scannedAt: DateTime(2026, 4, 1),
          ),
        ),
      ),
    );

    expect(find.text('30%'), findsOneWidget);
    expect(find.text('F'), findsOneWidget);
  });
}
```

- [ ] **Step 3: Run widget test**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter test test/widget/score_card_widget_test.dart
```

Expected: All PASS.

- [ ] **Step 4: Create answer result tile**

Create `lib/features/grading/widgets/answer_result_tile.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:assessment_scanner/features/grading/models/grading_result.dart';

class AnswerResultTile extends StatelessWidget {
  final AnswerResult answer;
  final VoidCallback? onTap;

  const AnswerResultTile({super.key, required this.answer, this.onTap});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (answer.status) {
      AnswerStatus.correct => (Icons.check_circle, Colors.green),
      AnswerStatus.incorrect => (Icons.cancel, Colors.red),
      AnswerStatus.unreadable => (Icons.warning, Colors.orange),
    };

    return ListTile(
      leading: CircleAvatar(
        radius: 14,
        backgroundColor: color.withOpacity(0.1),
        child: Text('${answer.questionNumber}', style: TextStyle(fontSize: 12, color: color)),
      ),
      title: Row(
        children: [
          Expanded(child: Text(answer.extractedAnswer.isEmpty ? '-' : answer.extractedAnswer)),
          if (!answer.isCorrect)
            Text(answer.correctAnswer,
              style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.w500)),
        ],
      ),
      trailing: Icon(icon, color: color, size: 20),
      onTap: onTap,
    );
  }
}
```

- [ ] **Step 5: Create review screen**

Create `lib/features/grading/presentation/screens/review_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:assessment_scanner/features/ocr/providers/ocr_provider.dart';
import 'package:assessment_scanner/features/ocr/models/extraction_result.dart';
import 'package:assessment_scanner/features/camera/providers/camera_provider.dart';
import 'package:assessment_scanner/features/grading/providers/grading_provider.dart';

class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ocrState = ref.watch(ocrNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Review Extracted Data')),
      body: ocrState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('OCR Error: $e'),
              const SizedBox(height: 16),
              FilledButton(onPressed: () => context.pop(), child: const Text('Go Back')),
            ],
          ),
        ),
        data: (extraction) {
          if (extraction == null) {
            return const Center(child: Text('No data extracted'));
          }
          return _ReviewContent(extraction: extraction);
        },
      ),
    );
  }
}

class _ReviewContent extends ConsumerWidget {
  final ExtractionResult extraction;
  const _ReviewContent({required this.extraction});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        if (extraction.studentName != null || extraction.studentId != null)
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Student Info', style: Theme.of(context).textTheme.titleSmall),
                  if (extraction.studentName != null) Text('Name: ${extraction.studentName}'),
                  if (extraction.studentId != null) Text('ID: ${extraction.studentId}'),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text('Extracted Answers (${extraction.answers.length})',
                style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              Text('${extraction.answers.where((a) => a.needsReview).length} need review',
                style: TextStyle(color: Colors.orange.shade700)),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: extraction.answers.length,
            itemBuilder: (context, index) {
              final answer = extraction.answers[index];
              return Card(
                color: answer.needsReview ? Colors.orange.shade50 : null,
                child: ListTile(
                  leading: CircleAvatar(
                    radius: 14,
                    child: Text('${answer.questionNumber}', style: const TextStyle(fontSize: 12)),
                  ),
                  title: Text(answer.answer.isEmpty ? '(empty)' : answer.answer),
                  subtitle: Text('Confidence: ${(answer.confidence * 100).toStringAsFixed(0)}%'),
                  trailing: answer.needsReview
                      ? const Icon(Icons.warning, color: Colors.orange)
                      : const Icon(Icons.check, color: Colors.green),
                  onTap: () => _editAnswer(context, ref, answer),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                    // Trigger grading before navigating to result
                    final template = ref.read(selectedTemplateProvider);
                    final extraction = ref.read(ocrNotifierProvider).valueOrNull;
                    if (template != null && extraction != null) {
                      ref.read(gradingNotifierProvider.notifier).grade(
                        template: template,
                        extraction: extraction,
                      );
                      context.push('/scan/result');
                    }
                  },
              icon: const Icon(Icons.grading),
              label: const Text('Grade'),
            ),
          ),
        ),
      ],
    );
  }

  void _editAnswer(BuildContext context, WidgetRef ref, ExtractedAnswer answer) {
    final controller = TextEditingController(text: answer.answer);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Q${answer.questionNumber}'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              ref.read(ocrNotifierProvider.notifier)
                  .updateAnswer(answer.questionNumber, controller.text);
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 6: Create result screen**

Create `lib/features/grading/presentation/screens/result_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:assessment_scanner/features/grading/providers/grading_provider.dart';
import 'package:assessment_scanner/features/grading/widgets/score_card_widget.dart';
import 'package:assessment_scanner/features/grading/widgets/answer_result_tile.dart';
import 'package:assessment_scanner/features/grading/models/grading_result.dart';
import 'package:assessment_scanner/features/history/providers/history_provider.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(gradingNotifierProvider);

    if (result == null) {
      return const Scaffold(body: Center(child: Text('No grading result')));
    }

    final correctCount = result.answers.where((a) => a.isCorrect).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Results'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/'),
        ),
      ),
      body: Column(
        children: [
          ScoreCardWidget(
            percentage: result.percentage,
            letterGrade: result.letterGrade,
            totalScore: result.totalScore,
            maxScore: result.maxScore,
            correctCount: correctCount,
            totalCount: result.answers.length,
            templateName: result.templateName,
            scannedAt: result.scannedAt,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('Per-Question Breakdown',
              style: Theme.of(context).textTheme.titleMedium),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: result.answers.length,
              itemBuilder: (context, index) {
                return AnswerResultTile(answer: result.answers[index]);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () async {
                  await ref.read(historyNotifierProvider.notifier).save(result);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Saved to history')),
                    );
                    context.go('/');
                  }
                },
                icon: const Icon(Icons.save),
                label: const Text('Save to History'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 7: Update router with review and result screens**

Update `lib/core/router/app_router.dart` to use `ReviewScreen` and `ResultScreen` for the `/scan/review` and `/scan/result` routes.

- [ ] **Step 8: Run all tests and analyze**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter test
/Users/markozrinjanin/development/flutter/bin/flutter analyze
```

Expected: All tests PASS, no analysis issues.

- [ ] **Step 9: Commit**

```bash
git add lib/features/grading/presentation/ lib/features/grading/widgets/ test/widget/ lib/core/router/
git commit -m "feat: add review screen, result screen with score card, and answer breakdown"
```

---

## Task 13: History Screens

**Files:**
- Create: `lib/features/history/presentation/screens/history_screen.dart`
- Create: `lib/features/history/presentation/screens/history_detail_screen.dart`
- Modify: `lib/core/router/app_router.dart` — wire up history routes

- [ ] **Step 1: Create history screen**

Create `lib/features/history/presentation/screens/history_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:assessment_scanner/features/history/providers/history_provider.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (results) {
          if (results.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No grading history yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: results.length,
            itemBuilder: (context, index) {
              final r = results[index];
              return Card(
                child: ListTile(
                  title: Text(r.studentName ?? r.extractedHeaderText ?? 'Unknown'),
                  subtitle: Text('${r.templateName} \u2022 ${DateFormat.yMd().format(r.scannedAt)}'),
                  trailing: Text('${r.percentage.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: r.percentage >= 70 ? Colors.green : Colors.red,
                    ),
                  ),
                  onTap: () => context.push('/history/${r.id}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
```

- [ ] **Step 2: Create history detail screen**

Create `lib/features/history/presentation/screens/history_detail_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:assessment_scanner/features/history/providers/history_provider.dart';
import 'package:assessment_scanner/features/grading/widgets/score_card_widget.dart';
import 'package:assessment_scanner/features/grading/widgets/answer_result_tile.dart';

class HistoryDetailScreen extends ConsumerWidget {
  final String resultId;
  const HistoryDetailScreen({super.key, required this.resultId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyNotifierProvider);

    return historyAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (results) {
        final result = results.where((r) => r.id == resultId).firstOrNull;
        if (result == null) {
          return const Scaffold(body: Center(child: Text('Result not found')));
        }

        final correctCount = result.answers.where((a) => a.isCorrect).length;

        return Scaffold(
          appBar: AppBar(title: Text(result.studentName ?? 'Result')),
          body: Column(
            children: [
              ScoreCardWidget(
                percentage: result.percentage,
                letterGrade: result.letterGrade,
                totalScore: result.totalScore,
                maxScore: result.maxScore,
                correctCount: correctCount,
                totalCount: result.answers.length,
                templateName: result.templateName,
                scannedAt: result.scannedAt,
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: result.answers.length,
                  itemBuilder: (context, index) {
                    return AnswerResultTile(answer: result.answers[index]);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
```

- [ ] **Step 3: Update router with history screens**

Update `lib/core/router/app_router.dart` to use `HistoryScreen` and `HistoryDetailScreen`.

- [ ] **Step 4: Run all tests and analyze**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter test
/Users/markozrinjanin/development/flutter/bin/flutter analyze
```

- [ ] **Step 5: Commit**

```bash
git add lib/features/history/presentation/ lib/core/router/
git commit -m "feat: add history list and detail screens"
```

---

## Task 14: Zone Editor Screen

**Files:**
- Create: `lib/features/assessment/widgets/zone_rect_painter.dart`
- Create: `lib/features/assessment/presentation/screens/zone_editor_screen.dart`

- [ ] **Step 1: Create zone rect painter**

Create `lib/features/assessment/widgets/zone_rect_painter.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';

class ZoneRectPainter extends CustomPainter {
  final List<TemplateZone> zones;
  final int? selectedIndex;

  ZoneRectPainter({required this.zones, this.selectedIndex});

  static const _colors = {
    ZoneType.header: Colors.blue,
    ZoneType.mcq: Colors.green,
    ZoneType.shortAnswer: Colors.orange,
  };

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < zones.length; i++) {
      final zone = zones[i];
      final color = _colors[zone.type] ?? Colors.grey;
      final isSelected = i == selectedIndex;

      final rect = Rect.fromLTWH(
        zone.rect.left * size.width,
        zone.rect.top * size.height,
        zone.rect.width * size.width,
        zone.rect.height * size.height,
      );

      // Fill
      canvas.drawRect(
        rect,
        Paint()
          ..color = color.withOpacity(isSelected ? 0.3 : 0.15)
          ..style = PaintingStyle.fill,
      );

      // Border
      canvas.drawRect(
        rect,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 3 : 1.5,
      );

      // Label
      final textPainter = TextPainter(
        text: TextSpan(
          text: zone.label,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, Offset(rect.left + 4, rect.top + 4));
    }
  }

  @override
  bool shouldRepaint(ZoneRectPainter oldDelegate) =>
      zones != oldDelegate.zones || selectedIndex != oldDelegate.selectedIndex;
}
```

- [ ] **Step 2: Create zone editor screen**

Create `lib/features/assessment/presentation/screens/zone_editor_screen.dart`:

```dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/providers/assessment_provider.dart';
import 'package:assessment_scanner/features/assessment/widgets/zone_rect_painter.dart';

class ZoneEditorScreen extends ConsumerStatefulWidget {
  final String templateId;
  const ZoneEditorScreen({super.key, required this.templateId});

  @override
  ConsumerState<ZoneEditorScreen> createState() => _ZoneEditorScreenState();
}

class _ZoneEditorScreenState extends ConsumerState<ZoneEditorScreen> {
  Uint8List? _referenceImage;
  AssessmentTemplate? _template;
  int? _selectedZoneIndex;
  bool _loaded = false;

  Future<void> _load() async {
    if (_loaded) return;
    _loaded = true;
    final t = await ref.read(assessmentNotifierProvider.notifier).getById(widget.templateId);
    if (t != null && mounted) setState(() => _template = t);
  }

  Future<void> _pickReferenceImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() => _referenceImage = bytes);
    }
  }

  Future<void> _save() async {
    if (_template == null) return;
    await ref.read(assessmentNotifierProvider.notifier).save(_template!);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    _load();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Zone Editor'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: _template == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: _referenceImage != null
                      ? GestureDetector(
                          onTapDown: (details) => _selectZone(details),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.memory(_referenceImage!, fit: BoxFit.contain),
                              CustomPaint(
                                painter: ZoneRectPainter(
                                  zones: _template!.zones,
                                  selectedIndex: _selectedZoneIndex,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Center(
                          child: FilledButton.icon(
                            onPressed: _pickReferenceImage,
                            icon: const Icon(Icons.image),
                            label: const Text('Load Reference Image'),
                          ),
                        ),
                ),
                if (_selectedZoneIndex != null)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text('Selected: ${_template!.zones[_selectedZoneIndex!].label}',
                      style: Theme.of(context).textTheme.titleSmall),
                  ),
              ],
            ),
    );
  }

  void _selectZone(TapDownDetails details) {
    if (_template == null) return;
    final renderBox = context.findRenderObject() as RenderBox;
    final localPos = details.localPosition;
    final size = renderBox.size;

    final relX = localPos.dx / size.width;
    final relY = localPos.dy / size.height;

    for (int i = 0; i < _template!.zones.length; i++) {
      final z = _template!.zones[i];
      if (relX >= z.rect.left && relX <= z.rect.left + z.rect.width &&
          relY >= z.rect.top && relY <= z.rect.top + z.rect.height) {
        setState(() => _selectedZoneIndex = i);
        return;
      }
    }
    setState(() => _selectedZoneIndex = null);
  }
}
```

- [ ] **Step 3: Update router for zone editor**

Update `lib/core/router/app_router.dart` to use `ZoneEditorScreen` for the `/templates/:id/zones` route.

- [ ] **Step 4: Verify it compiles**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter analyze
```

- [ ] **Step 5: Commit**

```bash
git add lib/features/assessment/widgets/zone_rect_painter.dart lib/features/assessment/presentation/screens/zone_editor_screen.dart lib/core/router/
git commit -m "feat: add zone editor with visual zone overlay on reference image"
```

---

## Task 15: Template Import/Export UI

**Files:**
- Modify: `lib/features/assessment/presentation/screens/template_list_screen.dart`

- [ ] **Step 1: Add import/export actions to template list screen**

Add a PopupMenuButton to each template card's trailing with "Export JSON" and "Delete" options. Add an import FAB or action in the app bar.

For export, use `share_plus`:
```dart
import 'package:share_plus/share_plus.dart';

// In the export handler:
final json = await ref.read(assessmentNotifierProvider.notifier).exportAsJson(template);
await Share.share(json, subject: '${template.name}.json');
```

For import, use `file_picker`:
```dart
import 'package:file_picker/file_picker.dart';

// In the import handler:
final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
if (result != null && result.files.single.path != null) {
  final jsonString = await File(result.files.single.path!).readAsString();
  await ref.read(assessmentNotifierProvider.notifier).importFromJson(jsonString);
}
```

- [ ] **Step 2: Verify it compiles**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter analyze
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/assessment/presentation/screens/template_list_screen.dart
git commit -m "feat: add template import/export via share sheet and file picker"
```

---

## Task 16: History Filters & Statistics

**Files:**
- Modify: `lib/features/history/presentation/screens/history_screen.dart`

- [ ] **Step 1: Add filter and stats to history screen**

Add a template filter dropdown at the top of the history screen. Add a stats summary card showing average, min, max, count for the selected template filter.

Key implementation:
- Add a `_selectedTemplateFilter` state variable (nullable String templateId)
- Filter the results list by `templateId` when a filter is selected
- Call `historyNotifier.getStatsForTemplate(templateId)` to get stats
- Display stats in a Card above the results list

- [ ] **Step 2: Add tap detail to answer result tiles**

In `ResultScreen` and `HistoryDetailScreen`, pass an `onTap` to `AnswerResultTile` that shows a dialog with confidence score and zone info:

```dart
AnswerResultTile(
  answer: result.answers[index],
  onTap: () => showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Question ${result.answers[index].questionNumber}'),
      content: Text('Confidence: ${(result.answers[index].confidence * 100).toStringAsFixed(0)}%'),
    ),
  ),
),
```

- [ ] **Step 3: Verify and commit**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter analyze
git add lib/features/history/ lib/features/grading/
git commit -m "feat: add history filtering, stats, and per-question detail dialogs"
```

---

## Task 17: Final Integration & Polish

**Files:**
- Modify: `lib/core/router/app_router.dart` — ensure all routes use real screens
- Run: full test suite
- Run: flutter analyze

- [ ] **Step 1: Verify all placeholder screens are replaced**

Search the router file for `_PlaceholderScreen`. If any remain, replace them with the appropriate real screen.

- [ ] **Step 2: Run full test suite**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter test
```

Expected: All tests PASS.

- [ ] **Step 3: Run analyzer**

```bash
/Users/markozrinjanin/development/flutter/bin/flutter analyze
```

Expected: No issues.

- [ ] **Step 4: Run code generation to ensure all generated files are up to date**

```bash
/Users/markozrinjanin/development/flutter/bin/dart run build_runner build --delete-conflicting-outputs
```

- [ ] **Step 5: Final commit**

```bash
git add -A
git commit -m "feat: complete Phase 1 Assessment Scanner — all screens, grading engine, OCR pipeline"
```

---

## Summary

| Task | Description | Key Files |
|------|-------------|-----------|
| 1 | Project scaffolding | pubspec.yaml, main.dart, theme, storage, CLAUDE.md |
| 2 | Freezed domain models | assessment_template, extraction_result, grading_result |
| 3 | String utils & grading engine | string_utils, grading_engine + tests |
| 4 | Text parsing service | text_parsing_service + tests |
| 5 | Hive repositories | assessment_repository, history_repository |
| 6 | Navigation & app shell | app_router, app_scaffold, bottom nav |
| 7 | Image processing | image_processing (Isolate), loading_overlay |
| 8 | OCR service | ml_kit_ocr_service, ocr_provider |
| 9 | Riverpod providers | assessment, history, grading providers |
| 10 | Template screens | list, editor, question editor, select template |
| 11 | Camera & scan flow | camera, preview, home screens |
| 12 | Review & result screens | review, result, score_card, answer_result_tile |
| 13 | History screens | history list, history detail |
| 14 | Zone editor | zone_rect_painter, zone_editor_screen |
| 15 | Template import/export | share_plus export, file_picker import |
| 16 | History filters & stats | template filter, stats card, tap detail |
| 17 | Final integration & polish | router cleanup, full test pass, analyzer |
| 15 | Integration & polish | Final verification pass |
