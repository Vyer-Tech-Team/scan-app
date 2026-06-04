import 'package:flutter/material.dart';
import 'package:assessment_scanner/features/grading/models/grading_result.dart';

class AnswerResultTile extends StatelessWidget {
  final AnswerResult answer;
  final VoidCallback? onTap;

  const AnswerResultTile({
    super.key,
    required this.answer,
    this.onTap,
  });

  Color get _statusColor {
    switch (answer.status) {
      case AnswerStatus.correct:
        return Colors.green;
      case AnswerStatus.incorrect:
        return Colors.red;
      case AnswerStatus.unreadable:
        return Colors.orange;
    }
  }

  Widget get _statusIcon {
    switch (answer.status) {
      case AnswerStatus.correct:
        return const Icon(Icons.check_circle, color: Colors.green);
      case AnswerStatus.incorrect:
        return const Icon(Icons.cancel, color: Colors.red);
      case AnswerStatus.unreadable:
        return const Icon(Icons.warning_amber_rounded, color: Colors.orange);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _statusColor;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        child: Text(
          '${answer.questionNumber}',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text('Answer: ${answer.extractedAnswer.isEmpty ? '—' : answer.extractedAnswer}'),
      subtitle: answer.status != AnswerStatus.correct
          ? Text(
              'Correct: ${answer.correctAnswer}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            )
          : null,
      trailing: _statusIcon,
      onTap: onTap,
    );
  }
}
