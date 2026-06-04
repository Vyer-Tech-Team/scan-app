import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:assessment_scanner/features/grading/models/grading_result.dart';
import 'package:assessment_scanner/features/grading/widgets/answer_result_tile.dart';
import 'package:assessment_scanner/features/grading/widgets/score_card_widget.dart';
import 'package:assessment_scanner/features/history/providers/history_provider.dart';

class HistoryDetailScreen extends ConsumerWidget {
  final String resultId;

  const HistoryDetailScreen({super.key, required this.resultId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyNotifierProvider);

    return historyAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Result')),
        body: Center(
          child: Text('Error loading result: $error'),
        ),
      ),
      data: (results) {
        GradingResult? result;
        for (final r in results) {
          if (r.id == resultId) {
            result = r;
            break;
          }
        }

        if (result == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Result')),
            body: const Center(child: Text('Result not found')),
          );
        }

        return _DetailContent(result: result);
      },
    );
  }
}

class _DetailContent extends StatelessWidget {
  final GradingResult result;

  const _DetailContent({required this.result});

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

  @override
  Widget build(BuildContext context) {
    final correctCount =
        result.answers.where((a) => a.status == AnswerStatus.correct).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(result.studentName ?? 'Result'),
      ),
      body: ListView(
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
    );
  }
}
