class StringUtils {
  StringUtils._();

  static String normalizeAnswer(String input) {
    if (input.isEmpty) return '';
    var result = input.replaceAll(RegExp(r'\s+'), ' ').trim();
    result = result.replaceAll(RegExp(r'^[.,;:!?]+'), '');
    result = result.replaceAll(RegExp(r'[.,;:!?]+$'), '');
    return result.toLowerCase().trim();
  }

  static bool matchAnswers(String extracted, String correct) {
    return normalizeAnswer(extracted) == normalizeAnswer(correct);
  }
}
