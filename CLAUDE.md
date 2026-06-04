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
