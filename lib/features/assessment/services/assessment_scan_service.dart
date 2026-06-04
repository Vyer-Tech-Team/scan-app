import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:assessment_scanner/core/config/api_config.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/services/assessment_scan_mapper.dart';
import 'package:assessment_scanner/features/assessment/services/scan_failure.dart';

/// Wraps the StudentLens `/assessments/scan` endpoint. Pure mapping logic
/// lives in [mapScanResponse]; this class owns the multipart upload and
/// HTTP-error → [ScanFailure] classification.
class AssessmentScanService {
  AssessmentScanService({
    http.Client? client,
    String? baseUrl,
    Duration timeout = const Duration(seconds: 30),
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? kStudentLensBaseUrl,
        _timeout = timeout;

  final http.Client _client;
  final String _baseUrl;
  final Duration _timeout;

  Future<AssessmentTemplate> scanFromPhoto(Uint8List bytes) async {
    final uri = Uri.parse('$_baseUrl/assessments/scan');
    final request = http.MultipartRequest('POST', uri)
      ..files.add(http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: 'scan.png',
      ));

    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(_timeout);
      response = await http.Response.fromStream(streamed).timeout(_timeout);
    } on SocketException {
      throw const BackendUnreachable();
    } on TimeoutException {
      throw const BackendUnreachable();
    } on http.ClientException {
      throw const BackendUnreachable();
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ServerError(status: response.statusCode, body: response.body);
    }

    final Map<String, dynamic> decoded;
    try {
      decoded = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw ParseError(reason: e.toString());
    }

    return mapScanResponse(decoded);
  }

  void close() => _client.close();
}
