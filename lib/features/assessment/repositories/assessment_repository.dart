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

  Future<AssessmentTemplate?> getByTestId(String testId) async {
    final all = await getAll();
    for (final t in all) {
      if (t.testId == testId) return t;
    }
    return null;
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
