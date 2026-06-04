import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:assessment_scanner/shared/widgets/app_scaffold.dart';
import 'package:assessment_scanner/features/camera/presentation/screens/home_screen.dart';
import 'package:assessment_scanner/features/camera/presentation/screens/camera_screen.dart';
import 'package:assessment_scanner/features/camera/presentation/screens/preview_screen.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/presentation/screens/template_list_screen.dart';
import 'package:assessment_scanner/features/assessment/presentation/screens/template_editor_screen.dart';
import 'package:assessment_scanner/features/assessment/presentation/screens/scan_template_screen.dart';
import 'package:assessment_scanner/features/assessment/presentation/screens/select_template_screen.dart';
import 'package:assessment_scanner/features/assessment/presentation/screens/zone_editor_screen.dart';
import 'package:assessment_scanner/features/grading/presentation/screens/review_screen.dart';
import 'package:assessment_scanner/features/grading/presentation/screens/result_screen.dart';
import 'package:assessment_scanner/features/history/presentation/screens/history_screen.dart';
import 'package:assessment_scanner/features/history/presentation/screens/history_detail_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        final location = state.uri.path;
        int index = 0;
        if (location.startsWith('/templates')) index = 1;
        if (location.startsWith('/history')) index = 2;

        return AppScaffold(
          currentIndex: index,
          onTabChanged: (i) {
            switch (i) {
              case 0:
                context.go('/');
              case 1:
                context.go('/templates');
              case 2:
                context.go('/history');
            }
          },
          child: child,
        );
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/templates',
          builder: (context, state) => const TemplateListScreen(),
          routes: [
            GoRoute(
              path: 'new',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) =>
                  const TemplateEditorScreen(templateId: null),
            ),
            // Must precede ':id' — go_router matches in declaration order
            // and ':id' would otherwise consume 'scan' as the template id.
            GoRoute(
              path: 'scan',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => const ScanTemplateScreen(),
              routes: [
                GoRoute(
                  path: 'review',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) {
                    final template = state.extra as AssessmentTemplate;
                    return TemplateEditorScreen(initialTemplate: template);
                  },
                ),
              ],
            ),
            GoRoute(
              path: ':id',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => TemplateEditorScreen(
                templateId: state.pathParameters['id'],
              ),
              routes: [
                GoRoute(
                  path: 'zones',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => ZoneEditorScreen(
                    templateId: state.pathParameters['id']!,
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/history',
          builder: (context, state) => const HistoryScreen(),
          routes: [
            GoRoute(
              path: ':id',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => HistoryDetailScreen(
                resultId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/scan',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const CameraScreen(),
      routes: [
        GoRoute(
          path: 'preview',
          builder: (context, state) => const PreviewScreen(),
        ),
        GoRoute(
          path: 'select-template',
          builder: (context, state) => const SelectTemplateScreen(),
        ),
        GoRoute(
          path: 'review',
          builder: (context, state) => const ReviewScreen(),
        ),
        GoRoute(
          path: 'result',
          builder: (context, state) => const ResultScreen(),
        ),
      ],
    ),
  ],
);
