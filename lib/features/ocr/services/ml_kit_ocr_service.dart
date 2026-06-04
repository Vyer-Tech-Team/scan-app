import 'dart:developer' as dev;
import 'dart:io';
import 'dart:typed_data';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';
import 'package:assessment_scanner/core/utils/image_processing.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/ocr/models/extraction_result.dart';
import 'package:assessment_scanner/features/ocr/services/text_parsing_service.dart';

class MlKitOcrService {
  final _textRecognizer = TextRecognizer();
  final _parser = TextParsingService();

  Future<ExtractionResult> processImage({
    required Uint8List imageBytes,
    required AssessmentTemplate template,
  }) async {
    String? studentName;
    String? studentId;
    String? headerRawText;
    final allAnswers = <ExtractedAnswer>[];

    dev.log(
      '[OCR-DIAG] processImage start | image=${imageBytes.length}B | '
      'template="${template.name}" | zones=${template.zones.length} | '
      'questions=${template.questions.length}',
      name: 'scan',
    );

    for (final zone in template.zones) {
      dev.log(
        '[OCR-DIAG] zone ${zone.id} | type=${zone.type.name} | label="${zone.label}" | '
        'rect=(L=${zone.rect.left}, T=${zone.rect.top}, W=${zone.rect.width}, H=${zone.rect.height}) | '
        'questionRange=${zone.questionRange == null ? "NULL" : "${zone.questionRange!.start}-${zone.questionRange!.end}"}',
        name: 'scan',
      );

      final zoneCrop = ImageProcessing.cropToZone(
        imageBytes, zone.rect.left, zone.rect.top, zone.rect.width, zone.rect.height,
      );
      dev.log('[OCR-DIAG]   crop bytes=${zoneCrop.length}', name: 'scan');

      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/zone_${zone.id}.jpg');
      await tempFile.writeAsBytes(zoneCrop);

      final inputImage = InputImage.fromFilePath(tempFile.path);
      final recognized = await _textRecognizer.processImage(inputImage);

      await tempFile.delete().catchError((Object _) => tempFile);
      final blockConfidence = _averageConfidence(recognized);
      dev.log(
        '[OCR-DIAG]   ml-kit blocks=${recognized.blocks.length} '
        'avgConfidence=${blockConfidence.toStringAsFixed(2)} '
        'text="${recognized.text.replaceAll('\n', '⏎').substring(0, recognized.text.length > 200 ? 200 : recognized.text.length)}"',
        name: 'scan',
      );

      switch (zone.type) {
        case ZoneType.header:
          headerRawText = recognized.text;
          final config = zone.headerConfig ?? const HeaderConfig();
          final headerResult = _parser.parseHeader(recognized.text, config);
          studentName = headerResult.name;
          studentId = headerResult.id;
          dev.log('[OCR-DIAG]   header-parsed name="$studentName" id="$studentId"', name: 'scan');
          break;
        case ZoneType.mcq:
          if (zone.questionRange != null) {
            final parsed = _parser.parseMcqZone(recognized.text, zone.questionRange!, zone.id, blockConfidence);
            allAnswers.addAll(parsed);
            dev.log('[OCR-DIAG]   mcq-parsed count=${parsed.length}', name: 'scan');
          } else {
            dev.log('[OCR-DIAG]   SKIPPED mcq zone — questionRange is NULL', name: 'scan');
          }
          break;
        case ZoneType.shortAnswer:
          if (zone.questionRange != null) {
            final parsed = _parser.parseShortAnswerZone(recognized.text, zone.questionRange!, zone.id, blockConfidence);
            allAnswers.addAll(parsed);
            dev.log('[OCR-DIAG]   short-parsed count=${parsed.length}', name: 'scan');
          } else {
            dev.log('[OCR-DIAG]   SKIPPED shortAnswer zone — questionRange is NULL', name: 'scan');
          }
          break;
      }
    }

    allAnswers.sort((a, b) => a.questionNumber.compareTo(b.questionNumber));
    dev.log(
      '[OCR-DIAG] processImage done | totalAnswers=${allAnswers.length} | '
      'studentName="$studentName" | studentId="$studentId"',
      name: 'scan',
    );

    return ExtractionResult(
      studentName: studentName, studentId: studentId, headerRawText: headerRawText, answers: allAnswers,
    );
  }

  double _averageConfidence(RecognizedText recognized) {
    if (recognized.blocks.isEmpty) return 0.0;
    double total = 0;
    int count = 0;
    for (final block in recognized.blocks) {
      for (final line in block.lines) {
        for (final element in line.elements) {
          total += element.confidence ?? 0.0;
          count++;
        }
      }
    }
    return count > 0 ? total / count : 0.0;
  }

  void dispose() {
    _textRecognizer.close();
  }
}
