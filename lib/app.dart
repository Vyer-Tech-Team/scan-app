import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:assessment_scanner/core/theme/app_theme.dart';
import 'package:assessment_scanner/core/router/app_router.dart';

class AssessmentScannerApp extends ConsumerWidget {
  const AssessmentScannerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Assessment Scanner',
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
