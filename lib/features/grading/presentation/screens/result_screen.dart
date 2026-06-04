import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:assessment_scanner/features/grading/models/grading_result.dart';
import 'package:assessment_scanner/features/grading/providers/grading_provider.dart';
import 'package:assessment_scanner/features/grading/widgets/answer_result_tile.dart';
import 'package:assessment_scanner/features/grading/widgets/score_card_widget.dart';
import 'package:assessment_scanner/features/history/providers/history_provider.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(gradingNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Result'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/'),
        ),
        automaticallyImplyLeading: false,
      ),
      body: result == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.quiz_outlined,
                      size: 72,
                      color: Theme.of(context).colorScheme.outline),
                  const SizedBox(height: 16),
                  const Text('No grading result available'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Go Home'),
                  ),
                ],
              ),
            )
          : _ResultContent(result: result),
    );
  }
}

class _ResultContent extends ConsumerWidget {
  final GradingResult result;

  const _ResultContent({required this.result});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final correctCount =
        result.answers.where((a) => a.status == AnswerStatus.correct).length;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ScoreCardWidget(
                percentage: result.percentage,
                letterGrade: result.letterGrade,
                correctCount: correctCount,
                totalCount: result.answers.length,
                totalScore: result.totalScore,
                maxScore: result.maxScore,
                templateName: result.templateName,
              ),
              if (result.studentName != null) ...[
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(result.studentName!),
                    subtitle: result.studentId != null
                        ? Text('ID: ${result.studentId}')
                        : null,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'Answer Breakdown',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...result.answers.map(
                (answer) => AnswerResultTile(
                  answer: answer,
                  onTap: () => _showConfidenceDialog(context, answer.confidence),
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: () => _saveToHistory(context, ref),
              icon: const Icon(Icons.save_alt),
              label: const Text('Save to History'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showConfidenceDialog(BuildContext context, double confidence) {
    final pct = (confidence * 100).toStringAsFixed(0);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confidence Score'),
        content: Text('$pct%'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveToHistory(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(historyNotifierProvider.notifier).save(result);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved to history')),
        );
        context.go('/');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e')),
        );
      }
    }
  }
}
