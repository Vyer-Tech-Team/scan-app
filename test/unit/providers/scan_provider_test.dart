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
