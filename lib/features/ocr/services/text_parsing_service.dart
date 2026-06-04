import 'package:assessment_scanner/core/constants/app_constants.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/ocr/models/extraction_result.dart';

class HeaderParseResult {
  final String? name;
  final String? id;
  const HeaderParseResult({this.name, this.id});
}

class TextParsingService {
  static final _numberedLinePattern = RegExp(r'(\d+)\s*[.:\-\)]\s*(.+)');

  HeaderParseResult parseHeader(String text, HeaderConfig config) {
    if (text.trim().isEmpty) return const HeaderParseResult();
    final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    String? name;
    String? id;
    if (config.nameLineIndex < lines.length) name = lines[config.nameLineIndex].trim();
    if (config.idLineIndex != null && config.idLineIndex! < lines.length) id = lines[config.idLineIndex!].trim();
    return HeaderParseResult(name: name, id: id);
  }

  List<ExtractedAnswer> parseMcqZone(String text, QuestionRange range, String zoneId, double blockConfidence) {
    final parsed = _parseNumberedLines(text);
    final answers = <ExtractedAnswer>[];
    final needsReview = blockConfidence < AppConstants.confidenceThreshold;
    for (int q = range.start; q <= range.end; q++) {
      final rawAnswer = parsed[q];
      if (rawAnswer != null) {
        answers.add(ExtractedAnswer(questionNumber: q, answer: rawAnswer.trim().toUpperCase(), confidence: blockConfidence, needsReview: needsReview, zoneId: zoneId));
      }
    }
    return answers;
  }

  List<ExtractedAnswer> parseShortAnswerZone(String text, QuestionRange range, String zoneId, double blockConfidence) {
    final parsed = _parseNumberedLines(text);
    final answers = <ExtractedAnswer>[];
    final needsReview = blockConfidence < AppConstants.confidenceThreshold;
    for (int q = range.start; q <= range.end; q++) {
      final rawAnswer = parsed[q];
      if (rawAnswer != null) {
        answers.add(ExtractedAnswer(questionNumber: q, answer: rawAnswer.trim(), confidence: blockConfidence, needsReview: needsReview, zoneId: zoneId));
      }
    }
    return answers;
  }

  Map<int, String> _parseNumberedLines(String text) {
    final result = <int, String>{};
    for (final line in text.split('\n')) {
      final match = _numberedLinePattern.firstMatch(line.trim());
      if (match != null) {
        final number = int.tryParse(match.group(1)!);
        final answer = match.group(2)!;
        if (number != null) result[number] = answer;
      }
    }
    return result;
  }
}
