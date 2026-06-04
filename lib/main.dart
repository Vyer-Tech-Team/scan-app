import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:assessment_scanner/core/services/storage_service.dart';
import 'package:assessment_scanner/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  runApp(const ProviderScope(child: AssessmentScannerApp()));
}
