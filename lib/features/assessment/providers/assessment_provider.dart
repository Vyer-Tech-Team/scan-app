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
