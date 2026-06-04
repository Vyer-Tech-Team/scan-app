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

      if (extracted.needsReview && extracted.confidence < AppConstants.confidenceThreshold) {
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

      final isCorrect = StringUtils.matchAnswers(extracted.answer, question.correctAnswer);
      if (isCorrect) totalScore += question.points;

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
      if (percentage >= entry.value) return entry.key;
    }
    return sorted.last.key;
  }
}
