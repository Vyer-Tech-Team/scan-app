import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';

class QuestionEditorWidget extends StatefulWidget {
  final List<Question> questions;
  final ValueChanged<List<Question>> onChanged;

  const QuestionEditorWidget({
    super.key,
    required this.questions,
    required this.onChanged,
  });

  @override
  State<QuestionEditorWidget> createState() => _QuestionEditorWidgetState();
}

class _QuestionEditorWidgetState extends State<QuestionEditorWidget> {
  static const _uuid = Uuid();

  List<Question> _questions = [];

  @override
  void initState() {
    super.initState();
    _questions = List.from(widget.questions);
  }

  void _addQuestions(QuestionType type, int count) {
    final startNumber = _questions.isEmpty ? 1 : (_questions.last.number + 1);
    final newQuestions = List.generate(count, (i) {
      return Question(
        id: _uuid.v4(),
        number: startNumber + i,
        type: type,
        correctAnswer: type == QuestionType.trueFalse ? 'T' : '',
        points: 1.0,
      );
    });
    setState(() {
      _questions = [..._questions, ...newQuestions];
    });
    widget.onChanged(_questions);
  }

  void _showBulkAddDialog(QuestionType type) async {
    int count = 5;
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Add ${_typeLabel(type)} Questions'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('How many questions to add?'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: count > 1
                        ? () => setDialogState(() => count--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Text('$count', style: Theme.of(ctx).textTheme.headlineSmall),
                  IconButton(
                    onPressed: count < 50
                        ? () => setDialogState(() => count++)
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, count),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    if (result != null && result > 0) {
      _addQuestions(type, result);
    }
  }

  String _typeLabel(QuestionType type) {
    switch (type) {
      case QuestionType.mcq:
        return 'Multiple Choice';
      case QuestionType.trueFalse:
        return 'True/False';
      case QuestionType.shortAnswer:
        return 'Short Answer';
    }
  }

  void _updateQuestion(int index, Question updated) {
    setState(() {
      _questions = [
        ..._questions.sublist(0, index),
        updated,
        ..._questions.sublist(index + 1),
      ];
    });
    widget.onChanged(_questions);
  }

  void _deleteQuestion(int index) {
    setState(() {
      _questions = List.from(_questions)..removeAt(index);
      // Re-number remaining questions
      _questions = _questions
          .asMap()
          .entries
          .map((e) => e.value.copyWith(number: e.key + 1))
          .toList();
    });
    widget.onChanged(_questions);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Questions (${_questions.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            PopupMenuButton<QuestionType>(
              onSelected: _showBulkAddDialog,
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: QuestionType.mcq,
                  child: const Text('Multiple Choice'),
                ),
                PopupMenuItem(
                  value: QuestionType.trueFalse,
                  child: const Text('True/False'),
                ),
                PopupMenuItem(
                  value: QuestionType.shortAnswer,
                  child: const Text('Short Answer'),
                ),
              ],
              child: FilledButton.tonal(
                onPressed: null,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.add, size: 18),
                    SizedBox(width: 4),
                    Text('Add Questions'),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_drop_down, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (_questions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No questions yet. Use "Add Questions" to get started.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _questions.length,
            itemBuilder: (context, index) {
              return _QuestionCard(
                question: _questions[index],
                onChanged: (updated) => _updateQuestion(index, updated),
                onDelete: () => _deleteQuestion(index),
              );
            },
          ),
      ],
    );
  }
}

class _QuestionCard extends StatefulWidget {
  final Question question;
  final ValueChanged<Question> onChanged;
  final VoidCallback onDelete;

  const _QuestionCard({
    required this.question,
    required this.onChanged,
    required this.onDelete,
  });

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard> {
  late TextEditingController _answerController;
  late TextEditingController _pointsController;

  @override
  void initState() {
    super.initState();
    _answerController = TextEditingController(text: widget.question.correctAnswer);
    _pointsController = TextEditingController(text: widget.question.points.toString());
  }

  @override
  void dispose() {
    _answerController.dispose();
    _pointsController.dispose();
    super.dispose();
  }

  static const _mcqOptions = ['A', 'B', 'C', 'D', 'E'];

  @override
  Widget build(BuildContext context) {
    final q = widget.question;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  child: Text('${q.number}', style: const TextStyle(fontSize: 12)),
                ),
                const SizedBox(width: 8),
                Text(
                  _typeLabel(q.type),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const Spacer(),
                // Points field
                SizedBox(
                  width: 64,
                  child: TextField(
                    controller: _pointsController,
                    decoration: const InputDecoration(
                      labelText: 'Pts',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (val) {
                      final pts = double.tryParse(val) ?? q.points;
                      widget.onChanged(q.copyWith(points: pts));
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: widget.onDelete,
                  icon: const Icon(Icons.delete_outline),
                  color: Theme.of(context).colorScheme.error,
                  iconSize: 20,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (q.expression != null && q.expression!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  q.expression!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.outline,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            if (q.type == QuestionType.mcq)
              _buildMcqSelector(q)
            else if (q.type == QuestionType.trueFalse)
              _buildTrueFalseSelector(q)
            else
              _buildShortAnswerField(q),
          ],
        ),
      ),
    );
  }

  Widget _buildMcqSelector(Question q) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Correct Answer', style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 6),
        SegmentedButton<String>(
          segments: _mcqOptions
              .map((o) => ButtonSegment(value: o, label: Text(o)))
              .toList(),
          selected: {q.correctAnswer.isEmpty ? 'A' : q.correctAnswer},
          onSelectionChanged: (selection) {
            _answerController.text = selection.first;
            widget.onChanged(q.copyWith(correctAnswer: selection.first));
          },
        ),
      ],
    );
  }

  Widget _buildTrueFalseSelector(Question q) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Correct Answer', style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 6),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'T', label: Text('True')),
            ButtonSegment(value: 'F', label: Text('False')),
          ],
          selected: {q.correctAnswer == 'F' ? 'F' : 'T'},
          onSelectionChanged: (selection) {
            _answerController.text = selection.first;
            widget.onChanged(q.copyWith(correctAnswer: selection.first));
          },
        ),
      ],
    );
  }

  Widget _buildShortAnswerField(Question q) {
    return TextField(
      controller: _answerController,
      decoration: const InputDecoration(
        labelText: 'Expected Answer',
        border: OutlineInputBorder(),
        isDense: true,
      ),
      onChanged: (val) => widget.onChanged(q.copyWith(correctAnswer: val)),
    );
  }

  String _typeLabel(QuestionType type) {
    switch (type) {
      case QuestionType.mcq:
        return 'Multiple Choice';
      case QuestionType.trueFalse:
        return 'True / False';
      case QuestionType.shortAnswer:
        return 'Short Answer';
    }
  }
}
