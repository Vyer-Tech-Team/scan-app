# Assessment Scanner - Design Spec

## Overview

Flutter mobile app (iOS + Android) that photographs paper-based assessments, extracts answers via on-device OCR, compares against reference answer keys, and auto-grades the assessment.

**Phase 1 scope:** Camera capture → OCR extraction → Grading. No cloud storage, no photo persistence to disk. Single-page assessments only (multi-page support is a future phase).

## Tech Stack

| Component | Choice | Rationale |
|-----------|--------|-----------|
| Framework | Flutter 3.x / Dart | Cross-platform mobile |
| State Management | Riverpod (with generators) | Scalable, testable, familiar |
| Models | Freezed | Immutable, JSON serialization, copyWith |
| OCR Engine | Google ML Kit (on-device) | Free, fast, no network required |
| Image Processing | `image` package + Isolates | Pre-processing before OCR |
| Edge Detection | `edge_detection` package | Auto-crop with perspective correction. Fallback: manual crop. If package is unmaintained, `opencv_dart` is an alternative. |
| Local Storage | Hive | Lightweight, fast for templates and history |
| Navigation | go_router | Declarative routing with App Router pattern |
| Camera | `camera` + `image_picker` | Native camera + gallery fallback |

## Data Models

All models use Freezed with `@freezed` annotation for immutability and JSON serialization.

### AssessmentTemplate

The reusable definition of an assessment type.

| Field | Type | Description |
|-------|------|-------------|
| id | String (UUID) | Unique identifier |
| name | String | Template name (e.g., "Math Quiz 3") |
| subject | String | Subject area |
| zones | List\<TemplateZone\> | Defined regions on the paper |
| questions | List\<Question\> | Answer key with correct answers |
| gradingScheme | GradingScheme | Simple or weighted |
| gradeThresholds | Map\<String, double\> | Letter grade cutoffs (A: 90, B: 80, etc.) |
| createdAt | DateTime | Creation timestamp |
| updatedAt | DateTime | Last modified timestamp |

### TemplateZone

A named region on the assessment page for targeted OCR.

| Field | Type | Description |
|-------|------|-------------|
| id | String (UUID) | Unique identifier |
| type | ZoneType | header, mcq, or shortAnswer |
| label | String | Display name (e.g., "Student Info") |
| rect | ZoneRect | Relative coordinates (0.0-1.0) |
| questionRange | QuestionRange? | Start/end question numbers this zone covers |
| headerConfig | HeaderConfig? | Only for header zones: line-to-field mapping |

`ZoneRect` contains `left`, `top`, `width`, `height` as doubles from 0.0 to 1.0, making them resolution-independent.

### QuestionRange

| Field | Type | Description |
|-------|------|-------------|
| start | int | First question number in this zone |
| end | int | Last question number in this zone |

### HeaderConfig

Defines how to parse lines in a header zone.

| Field | Type | Description |
|-------|------|-------------|
| nameLineIndex | int | Line index for student name (default 0) |
| idLineIndex | int? | Line index for student ID (default 1, null if no ID field) |

### Question

| Field | Type | Description |
|-------|------|-------------|
| id | String (UUID) | Unique identifier |
| number | int | Question number (1-based) |
| type | QuestionType | mcq, shortAnswer, or trueFalse |
| correctAnswer | String | The correct answer |
| points | double | Point value (default 1.0) |

### GradingResult

Output of grading one scanned assessment.

| Field | Type | Description |
|-------|------|-------------|
| id | String (UUID) | Unique identifier |
| templateId | String | Reference to AssessmentTemplate |
| templateName | String | Denormalized for history display |
| studentName | String? | Extracted from header zone |
| studentId | String? | Extracted from header zone |
| extractedHeaderText | String? | Raw header zone text as fallback identifier |
| answers | List\<AnswerResult\> | Per-question results |
| totalScore | double | Sum of earned points |
| maxScore | double | Sum of all question points |
| percentage | double | totalScore / maxScore * 100 |
| letterGrade | String | Derived from template thresholds |
| scannedAt | DateTime | When the assessment was scanned |

### AnswerResult

| Field | Type | Description |
|-------|------|-------------|
| questionNumber | int | Which question |
| extractedAnswer | String | What OCR extracted |
| correctAnswer | String | From the answer key |
| isCorrect | bool | Whether they match |
| confidence | double | ML Kit confidence (0.0-1.0) |
| status | AnswerStatus | correct, incorrect, or unreadable |

### Enums

- `ZoneType`: header, mcq, shortAnswer. Note: `trueFalse` questions are contained within `mcq` zones — the MCQ parser handles T/F answer patterns (e.g., "1. T", "2. F") the same as letter answers.
- `QuestionType`: mcq, shortAnswer, trueFalse
- `GradingScheme`: simple, weighted
- `AnswerStatus`: correct, incorrect, unreadable

## OCR & Parsing Pipeline

4-stage in-memory pipeline. No images are persisted to disk.

### Stage 1: Capture & Edge Detection

1. Camera captures high-resolution image
2. `edge_detection` package attempts auto-crop with perspective correction
3. User can manually adjust the crop frame if auto-detection fails or is inaccurate
4. Output: cropped, perspective-corrected image in memory

### Stage 2: Image Enhancement

Runs in a Dart `Isolate` to keep UI responsive.

1. Convert to grayscale
2. Apply adaptive contrast enhancement
3. Sharpen text edges
4. Optional binarization (black/white) for low-quality prints
5. Output: OCR-ready image

### Stage 3: Zone Extraction & OCR

1. Load the selected AssessmentTemplate and its zones
2. Crop the enhanced image into sub-images per zone using relative `rect` coordinates
3. Run Google ML Kit `TextRecognizer` on each zone independently
4. Each zone result includes raw recognized text + per-block confidence scores
5. Output: `Map<String, RecognizedText>` (zoneId → recognized text). `RecognizedText` is Google ML Kit's class — a transient pipeline type, not a Freezed model or persisted data.

### Stage 4: Structured Parsing

Zone-type-specific parsers extract structured data:

**Header zone parser:**
- Extract student name/ID using the zone's `HeaderConfig` (line-to-field mapping)
- Default: line 0 = name, line 1 = ID. Configurable via `HeaderConfig` on the `TemplateZone`.

**MCQ zone parser:**
- Detect `number. letter` patterns (e.g., "1. A", "2. C")
- Normalize answers to uppercase
- Handle common OCR misreads (0 → O, 1 → I)

**Short answer zone parser:**
- Detect `number. text` patterns
- Trim whitespace, normalize spacing

**Confidence handling:**
- All answers parsed from a single ML Kit text block inherit that block's confidence score
- Answers with confidence < 0.7 are flagged for manual review
- Output: `ExtractionResult` (see below) with structured answers + confidence flags

### ExtractionResult

Transient pipeline model — not persisted, used to pass data from OCR to the review screen and grading engine.

| Field | Type | Description |
|-------|------|-------------|
| studentName | String? | Extracted from header zone |
| studentId | String? | Extracted from header zone |
| headerRawText | String? | Raw header zone text for fallback identification |
| answers | List\<ExtractedAnswer\> | Parsed answers before grading |

### ExtractedAnswer

| Field | Type | Description |
|-------|------|-------------|
| questionNumber | int | Which question |
| answer | String | The extracted answer text |
| confidence | double | ML Kit block confidence (0.0-1.0) |
| needsReview | bool | True if confidence < 0.7 |
| zoneId | String | Which zone this came from |

### Manual Review Screen

After parsing, user sees all extracted data:
- High-confidence answers shown in normal text
- Low-confidence answers (< 0.7) highlighted in yellow
- User can tap any field to manually correct before grading
- "Grade" button proceeds to grading engine

## Grading Engine

Pure Dart service with no Flutter dependencies for full testability.

### Comparison Logic

| Question Type | Matching Rule |
|---------------|--------------|
| MCQ | Case-insensitive exact match (extractedAnswer.toUpperCase() == correctAnswer.toUpperCase()) |
| True/False | Case-insensitive exact match |
| Short Answer | Trimmed, whitespace-normalized (collapsed to single spaces), leading/trailing punctuation stripped, case-insensitive exact match. **Known limitation:** answers must match precisely after normalization — no fuzzy/synonym matching in Phase 1. |
| Unreadable | If confidence < 0.7 and user didn't manually correct → scores 0, tracked as "unreadable" |

### Scoring

- **Simple scheme:** each correct answer earns `question.points`, wrong/unreadable = 0
- **Weighted scheme:** same logic, different point values per question
- **Total score** = sum of earned points
- **Percentage** = totalScore / maxScore * 100
- **Letter grade** = derived from template's `gradeThresholds` map

Default thresholds: A >= 90, B >= 80, C >= 70, D >= 60, F < 60. Configurable per template.

## Template Editor

### Creation Flow

1. Enter basic info: name, subject
2. Optionally capture/select a reference photo of a blank assessment
3. If photo provided: visual zone editor (draw rectangles on the photo)
4. If no photo: abstract zone editor (list-based, type + question range)
5. Add questions with correct answers and point values
6. Save to Hive

### Visual Zone Editor

- Reference image displayed as background
- "Add Zone" button → select type (header/mcq/shortAnswer)
- Draw rectangle by dragging corners on the image
- Coordinates stored as relative (0.0-1.0) fractions
- Color-coded zones: blue = header, green = MCQ, orange = short answer
- Resize, move, delete zones

### Abstract Zone Editor (no photo)

- Simple list UI: add zones with type and question range
- Default rects: header = top 15% of page. If multiple answer zones, remaining 85% is split equally as vertical bands (e.g., two zones → 42.5% each). User can manually adjust rects later.
- Adjustable later via visual editor if a reference photo is added

### Question Editor

- Bulk add: "Add 20 MCQ questions" generates Q1-Q20
- Per-question: set correct answer (A/B/C/D picker for MCQ, text field for short answer)
- Set point values (default 1.0)
- Reorder and delete

### Import/Export

- Export as JSON via system share sheet
- Import JSON from file picker

## Navigation & Screens

### Route Structure

```
/                       → Home / Scan tab (dashboard with quick actions)
/scan                   → Camera capture screen
/scan/preview           → Image preview with crop/enhance
/scan/select-template   → Select template (required before OCR for zone definitions)
/scan/review            → OCR extraction review (manual corrections)
/scan/result            → Grading result display
/templates              → Template list
/templates/new          → Template editor (create)
/templates/:id          → Template editor (edit)
/templates/:id/zones    → Zone editor (with reference photo)
/history                → Grading history list
/history/:id            → Result detail view
```

### Bottom Navigation (3 tabs)

| Tab | Icon | Route | Purpose |
|-----|------|-------|---------|
| Scan | Camera | / | Primary action + recent results |
| Templates | Document | /templates | Template management |
| History | Clock | /history | Past grading results |

### Primary User Flow

1. Home → tap "Scan Assessment"
2. Camera screen → capture photo
3. Preview → auto edge detection + manual adjust → enhance
4. Select template (required before OCR — zones define how the image is cropped and parsed)
5. OCR runs using template zones → review extracted data → correct any flagged items
6. Grade → view grading result → save to history

## Results Display

### Score Card (top of result screen)

- Large percentage in a circular progress indicator
- Letter grade badge
- "18/25 correct" summary text
- Template name and date

### Per-Question List (below score card)

- Each row: question number, extracted answer, correct answer, status icon
- Green checkmark = correct
- Red X = incorrect
- Yellow warning = unreadable
- Tap row to see confidence score and source zone

### History Screen

- List of past results: student name, template name, score %, date
- Filter by template and date range
- Per-template stats card: average score, min, max, count graded
- Tap to view full result detail

## Storage

All local storage uses Hive with type adapters.

| Box | Contents | Key |
|-----|----------|-----|
| templates | AssessmentTemplate as JSON | template.id |
| results | GradingResult as JSON | result.id |
| settings | App preferences | string keys |

No images are persisted. Photos exist only in memory during the scan → grade flow.

## Error Handling

| Scenario | Behavior |
|----------|----------|
| Camera permission denied | Show explanation dialog with button to open settings |
| Edge detection fails | Fall back to manual crop UI |
| OCR returns empty text | Show error with option to retake photo or adjust enhancement |
| Low confidence extraction | Highlight in yellow, require manual review |
| Template not found | Prompt user to create or select template |
| Hive read/write failure | Show error toast, don't crash |

## Testing Strategy

| Layer | Coverage Target | Approach |
|-------|----------------|----------|
| Grading engine | 90% | Unit tests with known inputs/outputs |
| Text parsers | 80% | Unit tests with sample OCR output strings |
| Models | 100% | Freezed serialization round-trip tests |
| Repositories | 70% | Mock Hive, test CRUD operations |
| Providers | 70% | Riverpod container tests |
| Key screens | Widget tests | Camera mock, grading flow |

## Dependencies (pubspec.yaml)

```yaml
dependencies:
  flutter_riverpod: ^2.x
  riverpod_annotation: ^2.x
  camera: ^0.11.x
  image_picker: ^1.x
  google_mlkit_text_recognition: ^0.13.x
  image: ^4.x
  edge_detection: ^1.x
  hive: ^2.x
  hive_flutter: ^1.x
  go_router: ^14.x
  freezed_annotation: ^2.x
  json_annotation: ^4.x
  uuid: ^4.x
  intl: ^0.19.x
  path_provider: ^2.x

dev_dependencies:
  build_runner: ^2.x
  freezed: ^2.x
  json_serializable: ^6.x
  riverpod_generator: ^2.x
  flutter_test:
    sdk: flutter
  mocktail: ^1.x
```

## Out of Scope (Phase 1)

- S3 photo storage / cloud persistence
- Batch processing (scan multiple assessments sequentially)
- Claude Vision API fallback for handwritten text
- Cross-device sync
- Analytics dashboard
- PDF report generation
- Cyrillic / multi-language support
- Fuzzy matching for short answers
- Multi-page assessments (Phase 1 is single-page only)
