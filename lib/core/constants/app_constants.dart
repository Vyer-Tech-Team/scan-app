class AppConstants {
  AppConstants._();

  // OCR confidence threshold — below this, answers are flagged for review
  static const double confidenceThreshold = 0.7;

  // Default grade thresholds
  static const Map<String, double> defaultGradeThresholds = {
    'A': 90.0,
    'B': 80.0,
    'C': 70.0,
    'D': 60.0,
    'F': 0.0,
  };

  // Hive box names
  static const String templatesBox = 'templates';
  static const String resultsBox = 'results';
  static const String settingsBox = 'settings';
}
