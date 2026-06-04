import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:assessment_scanner/features/grading/widgets/score_card_widget.dart';

void main() {
  group('ScoreCardWidget', () {
    testWidgets('displays percentage and grade with correct count text',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ScoreCardWidget(
              percentage: 85,
              letterGrade: 'B',
              correctCount: 17,
              totalCount: 20,
              totalScore: 17.0,
              maxScore: 20.0,
              templateName: 'Math Test',
            ),
          ),
        ),
      );

      expect(find.text('85%'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('17/20 correct'), findsOneWidget);
      expect(find.text('Math Test'), findsOneWidget);
    });

    testWidgets('shows F grade for low score (30%)',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ScoreCardWidget(
              percentage: 30,
              letterGrade: 'F',
              correctCount: 6,
              totalCount: 20,
              totalScore: 6.0,
              maxScore: 20.0,
              templateName: 'Science Quiz',
            ),
          ),
        ),
      );

      expect(find.text('30%'), findsOneWidget);
      expect(find.text('F'), findsOneWidget);
      expect(find.text('6/20 correct'), findsOneWidget);
    });
  });
}
