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
