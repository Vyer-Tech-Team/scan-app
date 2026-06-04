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
