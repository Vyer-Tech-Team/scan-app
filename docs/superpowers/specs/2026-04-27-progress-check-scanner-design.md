# Progress Check Scanner — Design Spec

## Overview

Extends the existing Assessment Scanner (see `2026-04-01-assessment-scanner-design.md`) to support a new printed assessment format: **Progress Check** sheets used in Study Smart Tutors materials (Math Set 1, etc.).

**Format characteristics:**
- One assessment per page
- Each page has a fixed structure: title bar with subject + Common Core standard, vertical ID code on the left edge, "Progress Check N" heading, "I can…" learning objective, instructor-read directions, **exactly 4 numbered questions** (fill-in-the-blank style)
- A **tear-off answer sheet** at the bottom of the same page (separated by a scissors/dotted-line divider) carrying: matching ID code, Name, Date, "Try N" header, 4 numbered answer slots
- Same ID (e.g. `S1.M.PC.E.1`) appears on both halves — this is the key linking student answers back to the question template

**Workflow:**
- Teacher prints a sheet → student fills the answer-sheet portion → teacher tears it off → teacher scans the answer sheet
- App OCR's the ID, looks up the matching template, grades the 4 answers, records the result against the student name
- If a student fails, they retry on a fresh sheet in a later session as Try 2, then Try 3, etc. Each Try is a separate scan / separate result.

This spec is **additive** to the existing scanner. Generic templates (today's MCQ/short-answer flow) remain fully functional. No data migrations beyond optional-field additions to existing Freezed models.

## Goals & non-goals

**Goals:**
- Fast path for scanning Progress Check answer sheets — auto-detect ID, auto-load template, grade, save
- Two ways to create a Progress Check template: manual entry, or scan an answer-key sheet to auto-fill
- Track per-student progression across Try attempts in history
- Reuse existing pipeline (camera → enhance → OCR → parse → grade → result) and screens wherever possible

**Non-goals (Phase 1):**
- Fuzzy / synonym / equivalent-expression matching for short answers (manual teacher review covers this)
- Numeric tolerance (e.g., `10.0` ≡ `10`)
- Cross-attempt student identity beyond OCR-matched name strings (no student model)
- Bulk batch scanning multiple sheets in one session
- Auto-printing "next Try" sheets
- Multi-page Progress Checks
- PDF / print export of templates

## Tech stack

No new dependencies. Uses existing: Flutter, Riverpod (with generators), Freezed, Google ML Kit text recognition, `image` package, `edge_detection`, Hive, go_router.

## Data model

All Freezed-based, additive (no removals or breaking field changes). Run `build_runner build --delete-conflicting-outputs` after edits.

### `AssessmentTemplate` — new optional fields

| Field | Type | Purpose |
|-------|------|---------|
| `externalId` | `String?` | Printed ID (e.g., `S1.M.PC.E.1`). Used for OCR auto-matching. Indexed via a separate Hive map. |
| `standardCode` | `String?` | e.g., `4.NBT.A.1` (display only) |
| `iCanStatement` | `String?` | The "I can…" learning objective |
| `setName` | `String?` | e.g., `Math Set 1` (used to group templates in the list) |
| `passingThreshold` | `int?` | # of correct answers required to pass. Set to `4` by default on new Progress Check templates. Used to compute `passed` on results when non-null. Generic templates leave this `null` and continue to use letter-grade thresholds; `passed` is `null` (N/A) for those results. |

`externalId` uniqueness is validated in the template editor at save time. A separate Hive box `templates_by_external_id` (Map\<String, String\>) maps `externalId` → template UUID, kept in sync atomically with template create/update/delete. Used for O(1) lookup during scan.

### `Question` — add stem text

| Field | Type | Purpose |
|-------|------|---------|
| `text` | `String?` | Question stem (e.g., "Complete the statement: 40 is ___ times 4."). Optional for backward compat with existing demo templates. |

### `GradingResult` — add try / pass tracking

| Field | Type | Purpose |
|-------|------|---------|
| `tryNumber` | `int` | Defaults to `1`. Extracted from "Try N" header on the answer sheet. |
| `passed` | `bool?` | Derived: `correctCount >= template.passingThreshold` when threshold is non-null; `null` (N/A) for generic-template results |
| `studentDate` | `String?` | Raw handwritten date string from the answer sheet (e.g., `"1/12"`) — stored as-is, no parsing |
| `externalIdScanned` | `String?` | Raw OCR'd ID, kept for audit even if it didn't match a template |

### `AnswerResult` — add review flag

| Field | Type | Purpose |
|-------|------|---------|
| `requiresTeacherReview` | `bool` | True for short-answer questions where strict matching is unreliable; defaults to false for MCQ/TF |
| `teacherOverridden` | `bool` | True if a teacher manually accepted/rejected the auto-graded answer (audit only) |

### New enum

```dart
enum ScanMode {
  genericTemplate,           // existing flow
  progressCheckAnswerSheet,  // new fast path
}
```

## OCR & parsing pipeline

The current 4-stage pipeline (capture → enhance → zone OCR → parse) stays the same. Two additions for the Progress-Check fast path.

### Progress Check zone skeleton

Because every Progress Check answer sheet has the same fixed layout, the zone rects are hardcoded as a constant in code (`ProgressCheckZones.standard`) and reused across every Progress Check template. No visual zone editor for this format.

| Zone id | Role | Approximate relative rect |
|---------|------|---------------------------|
| `progressCheckHeader` | ID, Name, Date, Try N | top ~25% of the scanned area |
| `progressCheckAnswers` | 4 numbered answers | bottom ~75% |

These rects will be tuned during implementation against real photo samples. Templates of this format reference the skeleton zone IDs; they don't carry their own copies in Hive.

### New parsers in `text_parsing_service.dart`

Both consume `RecognizedText` from ML Kit and return data that fits the existing `ExtractionResult` shape.

**`progressCheckHeader` parser:**
- Find `ID:` or `ID :` line → capture the code, normalize whitespace, uppercase letter parts (`s1.m.pc.e.1` → `S1.M.PC.E.1`)
- Find `Name:` line → capture trailing text as student name
- Find `Date:` line → capture trailing text as raw date string
- Find `Try N` pattern (case-insensitive) → capture `N` as int, default to `1` if missing
- Apply existing OCR-misread heuristics (0↔O, 1↔I) only to the alphanumeric ID code

**`progressCheckAnswers` parser:**
- Find lines starting with `1.`, `2.`, `3.`, `4.` → capture trailing text per question
- For each parsed answer, set `requiresReview = true` if the matched template `Question.type == shortAnswer` and the answer text contains whitespace OR is longer than 3 characters (heuristic for "this is a phrase, not a single token")
- Confidence inheritance: same as existing — block-level confidence from ML Kit

### Pipeline order for `progressCheckAnswerSheet` mode

1. Capture + enhance (unchanged from existing pipeline)
2. OCR the full enhanced image once (single ML Kit call)
3. Crop to `progressCheckHeader` rect → run header parser → obtain `externalId`
4. **Repository lookup:** `templateRepository.findByExternalId(externalId)`
   - **Hit:** load that template, continue to step 5
   - **Miss:** navigate to template picker with the OCR'd ID pre-filled in the search box; banner offers a "+ Create Progress Check with this ID" shortcut
5. Crop to `progressCheckAnswers` rect → run answers parser using the loaded template's question types → produce 4 `ExtractedAnswer`s
6. Build `ExtractionResult` with `studentName`, `studentDate`, `tryNumber`, 4 answers, plus `externalIdScanned` for audit
7. Hand off to existing `ReviewScreen` → grading engine → `ResultScreen` (unchanged plumbing)

The existing generic-template pipeline is untouched and continues to use user-defined zones from the visual zone editor.

## Grading rules

Pure-Dart grading engine, no Flutter dependency. Existing per-question-type matching unchanged:

| Question type | Match rule |
|---------------|-----------|
| `mcq` | Case-insensitive exact match after upper-casing |
| `trueFalse` | Same as MCQ |
| `shortAnswer` | Trim → collapse whitespace → strip leading/trailing punctuation → case-insensitive exact match |

### New behavior: short-answer auto-flag for teacher review

After running the strict match, the engine sets `requiresTeacherReview = true` on the `AnswerResult` if **all** of these hold:
- Question type is `shortAnswer`
- `correctAnswer` contains whitespace OR is longer than 3 characters
- ML Kit confidence ≥ 0.7 (low-confidence is already flagged separately as "unreadable")

The strict match still produces an initial `isCorrect` value; the teacher can accept or override it on the result screen. Single-token short answers like `"10"` skip the flag and grade strictly.

### Teacher override flow

Each amber row on the result screen shows two buttons: **Mark correct** / **Mark incorrect**. Tapping one:
1. Sets `isCorrect` accordingly
2. Sets `requiresTeacherReview = false` and `teacherOverridden = true`
3. Recomputes `correctCount`, `totalScore`, `percentage`, `passed`
4. Persists on the in-memory result; saved to Hive when the user taps "Save"

The teacher can also edit extracted answer text on the upstream review screen (before tapping "Grade"); that just changes the input to grading and no override flags exist at that point yet.

### Pass/fail derivation

```
passed = (template.passingThreshold == null)
           ? null
           : correctCount >= template.passingThreshold
```

- Default for new Progress Check templates: `passingThreshold = 4` (mastery)
- Editable in the template editor (e.g., teacher could set `3` if they accept ¾)
- Generic templates: `passingThreshold` stays `null`; `passed` is `null` (N/A) and the result screen shows letter grade only

### Edge cases for grading

| Case | Behavior |
|------|----------|
| OCR confidence < 0.7 on an answer | Marked `unreadable`, `isCorrect = false`, amber row, teacher can manually enter the answer text → re-grades |
| Empty answer slot (student left blank) | Treated as `unreadable` |
| OCR misreads `0` as `O` or `1` as `I` for numeric answers | Existing post-processing in `text_parsing_service` handles these — applies when `correctAnswer` is purely numeric |

## UI & navigation

### Home screen (`/`)

Add a primary CTA "Scan Answer Sheet" alongside the existing "Scan (Generic)" button. The Progress Check fast path becomes the recommended primary flow.

### Templates list (`/templates`)

- Top "+ New" menu offers two choices: **Progress Check** vs **Generic Template**
- Templates with `setName` set are grouped under a section header for that set; templates without one fall into "Other"
- Each row shows `externalId` as a small chip when set

### New routes

| Route | Screen | Purpose |
|-------|--------|---------|
| `/scan/progress-check` | `CameraScreen` reused with `mode = progressCheckAnswerSheet` | Capture answer sheet |
| `/scan/progress-check/preview` | `PreviewScreen` reused | Crop / enhance |
| `/scan/progress-check/review` | `ReviewScreen` reused | Auto-loads matched template, or shows picker on miss |
| `/scan/progress-check/result` | `ResultScreen` reused | Result display + Try # + pass/fail badge |
| `/templates/new/progress-check` | New `ProgressCheckEditorScreen` | Form: setName, externalId, standardCode, iCanStatement, name, 4 question stems, 4 correct answers, passingThreshold |
| `/templates/new/progress-check/scan-key` | New `ScanAnswerKeyScreen` | Capture an answer-key sheet → OCR → prefill the editor → user reviews & saves |

Existing `/scan`, `/scan/preview`, etc. continue working unchanged for the generic flow.

### Result screen — Progress Check additions

- Pass/fail badge: green "PASSED — Try N" or amber "RETAKE NEEDED — Try N"
- Try # chip near the score
- Amber rows for `requiresTeacherReview = true` carry the Mark correct / Mark incorrect toggle described above

### History (`/history`)

- Existing list and filtering preserved
- Each row shows Try # when present (e.g., "Maria S. — Math Set 1 PC 1 — Try 2 — PASSED")
- New "By Student" tab groups results by OCR'd student-name string, showing the most recent attempt and a pass / retake-needed indicator. Out-of-scope for Phase 1: handling name typos / OCR variations across attempts (Phase 2 may need a student model)

## Error handling — Progress-Check-specific

Existing error rules from the original spec hold. New cases:

| Case | Behavior |
|------|----------|
| ID region OCR'd but text doesn't match the `S?.M.PC.E.?` shape | Treated as "no ID detected" → fall through to template picker with banner: "ID couldn't be read — pick template manually" |
| Valid ID extracted, no template found | Template picker opens with the OCR'd ID pre-filled in the search field; banner offers "+ Create Progress Check with this ID" shortcut |
| Two templates share the same `externalId` (data integrity issue) | Template editor save validates uniqueness and blocks save with inline error. If two slip through (e.g., import), most-recently-updated wins on lookup; warning toast on the result screen |
| `Try N` couldn't be read | Default `tryNumber = 1`, show editable Try field on the review screen |
| Fewer than 4 answer lines parsed | Each missing slot rendered as empty row with status `unreadable`, amber, awaiting manual entry |
| More than 4 answer lines parsed (OCR noise) | Take the first 4 numbered lines; extras dropped silently |
| User scans a non-answer-sheet (question portion or unrelated page) | Header parser fails to find ID + Name + Try → error: "Doesn't look like an answer sheet — retake or switch to Generic scan mode" |
| User scans the **full page** (questions + tear-off, not torn) | Works fine. Header zone OCR finds the ID at the top of the answer-sheet portion. The answers zone rect is anchored to the bottom of the sheet. |
| Student name field blank on the sheet | `studentName = null`. Result still saves; "By Student" history grouping treats null-name entries as "Unidentified" |
| User edits an answer on the review screen | Re-runs strict match → updates `isCorrect`, `correctCount`, `passed`. No DB write until user taps "Save" / "Grade" |
| Teacher saves a Progress Check template without all 4 questions filled | Validation blocks save: "Progress Checks require exactly 4 questions" |
| Hive lookup by `externalId` is slow with many templates | Mitigated by the secondary index map `templates_by_external_id` updated atomically on save/delete |

## Testing strategy

Existing test targets from the original spec hold. New tests:

| Layer | What to test | Approach |
|-------|--------------|----------|
| `ProgressCheckHeaderParser` | ID, Name, Date, Try N extraction from sample OCR strings | Unit tests in `text_parsing_service_test.dart`. Cover: clean text, OCR noise (`l`/`1`, extra spaces), missing fields, lowercase ID, missing "Try" line (defaults to 1) |
| `ProgressCheckAnswersParser` | 4-answer extraction; `requiresReview` flag for multi-token short answers | Unit tests with sample text fixtures including the four example questions from Math Set 1 PC 1 |
| Grading engine — short-answer auto-flag | `requiresTeacherReview` true for phrases, false for single tokens | Pure-Dart unit tests on `grading_engine.dart`. Cover: `"10"`, `"60, 10 times"`, `"It becomes 10 times greater."` |
| Grading engine — pass/fail | `passed` flips at the threshold boundary | Parameterized tests for thresholds 1–4 |
| Grading engine — teacher override | Override updates `isCorrect`, `correctCount`, `passed`; clears `requiresTeacherReview`; sets `teacherOverridden` | Unit tests on the override method |
| `templateRepository.findByExternalId` | Hit, miss, duplicate-ID handling, secondary-index sync on save/delete | Repository tests with in-memory Hive |
| `AssessmentTemplate` Freezed serialization | Round-trip of new optional fields, including null-default backward compat for old saved templates | JSON round-trip tests; load a fixture of an "old" template (no new fields) and verify it deserializes |
| `GradingResult` Freezed serialization | Round-trip of `tryNumber`, `passed`, `studentDate`, `externalIdScanned` | JSON round-trip tests |
| Provider tests | Scan flow with template auto-match (success), miss falls through to picker, miss + create-with-ID shortcut | Riverpod container tests with mocked OCR + repository |
| Widget test — Progress Check editor | Form validation: blocks save without 4 questions or with duplicate `externalId` | Widget test |
| Widget test — review screen amber toggle | Override toggle re-grades and updates pass/fail | Widget test |
| Integration test — fixture image | Capture a known photo committed under `test/fixtures/`, run the full pipeline through grading, assert the result | Single happy-path integration test |

### Coverage targets (mirrors original spec)

| Layer | Target |
|-------|--------|
| Grading engine (incl. new flag/override logic) | 90% |
| Text parsers (incl. two new parsers) | 80% |
| Models (Freezed serialization) | 100% |
| Repository (incl. `findByExternalId`) | 70% |
| Providers / screens | Key paths only |

## Out of scope for this iteration

- Fuzzy / synonym / equivalent-expression matching for short answers
- Numeric tolerance (`10.0` ≡ `10`)
- Cross-attempt student identity (using OCR'd name as a soft key only)
- Bulk batch scanning of multiple sheets in one session
- Auto-suggesting / auto-printing "next Try" sheets when a student fails
- PDF / print export of templates
- Multi-page Progress Checks
- Cyrillic / multi-language support (existing project constraint)
