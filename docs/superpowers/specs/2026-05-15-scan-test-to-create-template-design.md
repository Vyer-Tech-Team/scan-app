# Scan-test-to-create-template — Design

**Date:** 2026-05-15
**Status:** Approved
**Author:** Marko (with Claude)

## Problem

The app today supports one scan flow: photograph a student's filled answer
sheet, match it to a pre-existing `AssessmentTemplate`, OCR via Google ML
Kit, grade. Creating that template is manual — a multi-step editor where
the teacher names the test, defines zones, and enters every question and
correct answer by hand.

That manual setup is the friction. A teacher who wants to grade a math
worksheet has to type out every question's correct answer themselves before
ever scanning a student.

**Goal:** add a "scan the test itself" path that produces a populated
`AssessmentTemplate` from a single photo, so the teacher can go from
"printed worksheet on the desk" to "ready to grade students" in one shot.

## Scope (v1)

**In:**
- Math worksheets only (numeric answers), to match what the StudentLens
  backend handles today
- Single-page per scan (multi-page deferred)
- Backend reached over HTTP via `adb reverse tcp:8000 tcp:8000` →
  `http://localhost:8000`
- Result lands the user in the existing `TemplateEditorScreen`
  pre-populated, where they can review/edit/save
- Auto-generated placeholder zone so the existing student-grading pipeline
  still has something to use; refineable later via the existing zone editor

**Out:**
- MCQ / true-false / non-math detection (would need backend prompt changes)
- Multi-page tests
- Network-configuration UI (URL is hardcoded behind a single constant)
- Backend authentication
- Per-question type detection
- Offline/on-device fallback

## User flow

### Home screen rework
Today the home screen has one prominent card *"Scan Assessment / Start
Scanning"* that routes to `/scan` (student-grading workflow). The copy is
misleading.

Replace with **two cards**:

1. **Scan a Test** — *"Photograph a printed test to automatically create a
   grading template."* Routes to `/templates/scan` (new).
2. **Grade Student Work** — *"Photograph a student's filled answer sheet
   and grade it against an existing template."* Routes to `/scan`
   (existing flow, unchanged).

### Create-template-from-photo flow
1. User taps **Scan a Test** on home (or **Scan from photo** on the
   Templates list — same destination)
2. Camera screen opens (existing `CameraScreen` reused, or a thin
   `ScanTemplateScreen` if behavior diverges — see Components section)
3. User takes a photo or picks from gallery
4. App shows "Extracting questions…" while it POSTs the image (multipart)
   to `http://localhost:8000/assessments/scan`
5. On success → navigate to `TemplateEditorScreen` pre-populated with the
   extraction result; user reviews/edits/saves like a normal template
6. On error → snackbar with actionable message, stay on camera screen

## Data mapping (StudentLens → Flutter)

Backend response shape:
```json
{
  "test_id": "S1.M.PC.E.4",
  "standard": "4.NBT.B.5a",
  "skill": "Multiply two-digit by two-digit",
  "title": "Practice Check E",
  "directions": "Solve each problem.",
  "questions": [
    {"number": 1, "expression": "12 x 13", "correct_answer": 156},
    {"number": 2, "expression": "11 x 11", "correct_answer": 121}
  ]
}
```

Mapping to `AssessmentTemplate`:

| Backend field | Flutter field | Logic |
|---|---|---|
| (generated) | `AssessmentTemplate.id` | New UUID |
| `title` ?? `skill` | `name` | Fall back to skill if title is null |
| `skill` ?? `"Math"` | `subject` | |
| — | `gradingScheme` | Default `GradingScheme.simple` |
| — | `gradeThresholds` | Reuse whatever `TemplateEditorScreen`'s blank-template default uses today |
| (now) | `createdAt`, `updatedAt` | |
| `questions[].number` | `Question.number` | Direct |
| `questions[].correct_answer` | `Question.correctAnswer` | Stringified — integer values render without `.0` (e.g. `156`, not `156.0`); non-integer floats render as-is |
| `questions[].expression` | `Question.expression` | **New nullable field on `Question` model** — see Model changes |
| — | `Question.type` | Default `QuestionType.shortAnswer` (v1 is math-only) |
| — | `Question.points` | Default `1.0` |
| — | `Question.id` | New UUID per question |
| — | `zones` | One placeholder: `TemplateZone(id: uuid, type: shortAnswer, label: "Answers", rect: full-page (0,0,1,1), questionRange: 1..N)` |

**Dropped (not persisted):** `test_id`, `standard`, `directions`.

## Model changes

Add `String? expression` to the `Question` Freezed model:

```dart
@freezed
class Question with _$Question {
  const factory Question({
    required String id,
    required int number,
    required QuestionType type,
    required String correctAnswer,
    @Default(1.0) double points,
    String? expression,  // NEW
  }) = _Question;
  ...
}
```

Nullable so existing manually-created questions remain valid without a
migration. Stored in the Hive JSON blob (json_serializable handles it).

Run `dart run build_runner build --delete-conflicting-outputs` to
regenerate `assessment_template.freezed.dart` and `assessment_template.g.dart`.

## Components

### New files

```
lib/core/config/
  └── api_config.dart                     # const kStudentLensBaseUrl
                                          #   = "http://localhost:8000"

lib/features/assessment/services/
  └── assessment_scan_service.dart        # HTTP client, multipart upload,
                                          #   response → AssessmentTemplate mapping,
                                          #   error classification

lib/features/assessment/providers/
  └── scan_provider.dart                  # AsyncNotifier exposing
                                          #   scan(bytes) → AssessmentTemplate

lib/features/assessment/presentation/screens/
  └── scan_template_screen.dart           # Camera/gallery UI + loading state,
                                          #   navigates to template editor on success
```

### Modified files

| File | Change |
|---|---|
| `lib/features/assessment/models/assessment_template.dart` | Add `String? expression` to `Question` |
| `lib/features/assessment/presentation/screens/template_editor_screen.dart` | Accept optional pre-populated `AssessmentTemplate` via constructor; render `expression` inline beside each question's number/answer when present (read-only label) |
| `lib/features/assessment/presentation/screens/template_list_screen.dart` | Add "Scan from photo" action (FAB or app-bar action) routing to `/templates/scan` |
| `lib/features/camera/presentation/screens/home_screen.dart` | Replace single card with two cards: "Scan a Test" + "Grade Student Work", per the User flow section |
| `lib/core/router/app_router.dart` | Add `GoRoute(path: 'scan', ...)` under `/templates` for `ScanTemplateScreen` |
| `pubspec.yaml` | Add `http: ^1.2.0` |

### Service contract

```dart
class AssessmentScanService {
  AssessmentScanService({http.Client? client, String? baseUrl});

  Future<AssessmentTemplate> scanFromPhoto(Uint8List bytes);
  // POSTs multipart to {baseUrl}/assessments/scan with field "file"
  // 30s timeout. On 200 → maps response → AssessmentTemplate.
  // On non-2xx, parse-fail, or empty questions → throws a ScanFailure.
}

sealed class ScanFailure implements Exception {
  String get userMessage;  // Snackbar copy
}
class BackendUnreachable extends ScanFailure { ... }
class ServerError extends ScanFailure { final int status; final String body; ... }
class NoQuestionsDetected extends ScanFailure { ... }
class ParseError extends ScanFailure { final String reason; ... }
```

Internally factored so the **response→template mapping is a pure function**
(`AssessmentTemplate mapResponse(Map<String, dynamic> json)`), testable
without the HTTP layer.

### Provider contract

```dart
@riverpod
class TemplateScan extends _$TemplateScan {
  @override
  AsyncValue<AssessmentTemplate?> build() => const AsyncValue.data(null);

  Future<void> scan(Uint8List bytes) async {
    state = const AsyncValue.loading();
    try {
      final template = await ref.read(scanServiceProvider).scanFromPhoto(bytes);
      state = AsyncValue.data(template);
    } on ScanFailure catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void clear() => state = const AsyncValue.data(null);
}
```

Mark `keepAlive: true` — same lifecycle reason as the camera providers, the
result is consumed by a later screen.

## Error handling

| Failure | User-facing message |
|---|---|
| `BackendUnreachable` | "Backend unreachable. Make sure `adb reverse tcp:8000 tcp:8000` is running and the backend is started, then try again." |
| `ServerError` | "Server error ({status}). {server message, truncated}" |
| `NoQuestionsDetected` | "No questions detected in the photo. Try a clearer, well-lit shot of the whole worksheet." |
| `ParseError` | "Couldn't read the backend response. See logs." |

All shown as snackbars. User stays on `ScanTemplateScreen` so they can
retry without restarting the flow.

**HTTP timeout:** 30 seconds. Beyond that → `BackendUnreachable` with a
"this is taking too long" variant of the message.

## Tests

| Layer | File | Asserts |
|---|---|---|
| Mapper (pure) | `test/unit/services/assessment_scan_service_test.dart` | Canonical JSON → expected `AssessmentTemplate`. Title fallback to skill. Integer `correct_answer` stringifies without `.0`. Empty `questions` raises `NoQuestionsDetected`. Placeholder zone is generated with correct range. |
| Service (HTTP) | Same file | Multipart shape (field name `file`, content-type). 200 → template. 4xx/5xx → `ServerError` with body. `SocketException`/timeout → `BackendUnreachable`. Mocked via `http.MockClient`. |
| Provider | `test/unit/providers/scan_provider_test.dart` | `data(null)` → `loading` → `data(template)` on success; `loading` → `error(ScanFailure)` on failure. |
| Widget (light) | `test/widget/scan_template_screen_test.dart` | Loading state renders progress + correct copy. Error state shows snackbar with mapped message. Success state triggers navigation to template editor. No real network. |

## Dev setup

Add to README (or `docs/`):

```bash
# Before launching the Flutter app on a connected phone:
adb -s <device-id> reverse tcp:8000 tcp:8000

# Backend must be running:
cd ~/Desktop/StudentLens
.venv/bin/python -m uvicorn app.main:app --reload
```

**Optional debug affordance:** a "Test backend" tap in the Templates list
overflow menu (wrapped in `kDebugMode`) that hits `/health` and toasts the
result. Cheap signal during dev — defer to implementation taste.

## Risks & open questions

1. **`gradeThresholds` default** — need to read what `TemplateEditorScreen`
   uses when creating a blank template today, and reuse it. Implementation
   detail; not a design blocker.
2. **`stringify(correct_answer)` semantics** — backend currently returns
   `correct_answer` as `number` (per the JSON schema). For integers that
   show as `156.0` in Dart, we strip the trailing `.0`. Floats keep their
   decimals. Worth a unit test for the boundary case.
3. **What if the model misreads a math expression?** The teacher reviews
   in the template editor before saving — `expression` is shown inline so
   they can sanity-check. If they want to keep but correct an answer, they
   edit it. If multiple are wrong, they re-scan.

## What this is not

- Not a replacement for the existing student-grading flow. That stays as-is.
- Not a backend rewrite — uses the existing `/assessments/scan` endpoint
  unchanged.
- Not a refactor of zone-based OCR. The auto-generated placeholder zone is
  a bridge so existing grading code paths continue to work without changes.
