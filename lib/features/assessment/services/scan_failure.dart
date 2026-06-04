/// Errors that can surface from [AssessmentScanService.scanFromPhoto].
///
/// Each failure carries a [userMessage] suitable for a SnackBar — the UI
/// layer should never need to inspect the type, just display the message.
sealed class ScanFailure implements Exception {
  const ScanFailure();
  String get userMessage;
}

class BackendUnreachable extends ScanFailure {
  const BackendUnreachable();

  @override
  String get userMessage =>
      'Backend unreachable. Make sure `adb reverse tcp:8000 tcp:8000` is '
      'running and the backend is started, then try again.';
}

class ServerError extends ScanFailure {
  final int status;
  final String body;
  const ServerError({required this.status, required this.body});

  @override
  String get userMessage {
    final snippet = body.length > 200 ? '${body.substring(0, 200)}…' : body;
    return 'Server error ($status). $snippet';
  }
}

class NoQuestionsDetected extends ScanFailure {
  const NoQuestionsDetected();

  @override
  String get userMessage =>
      'No questions detected in the photo. Try a clearer, well-lit shot of '
      'the whole worksheet.';
}

class ParseError extends ScanFailure {
  final String reason;
  const ParseError({required this.reason});

  @override
  String get userMessage => "Couldn't read the backend response: $reason";
}
