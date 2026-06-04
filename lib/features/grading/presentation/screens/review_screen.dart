import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:assessment_scanner/features/camera/providers/camera_provider.dart';
import 'package:assessment_scanner/features/grading/providers/grading_provider.dart';
import 'package:assessment_scanner/features/ocr/providers/ocr_provider.dart';

class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ocrState = ref.watch(ocrNotifierProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Extraction'),
      ),
      body: ocrState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text('OCR failed: $error'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
        data: (extraction) {
          if (extraction == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.document_scanner_outlined,
                      size: 72, color: theme.colorScheme.outline),
                  const SizedBox(height: 16),
                  const Text('No extraction data available'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context.pop(),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Header card with student info
              Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person_outline,
                              color: theme.colorScheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Student: ${extraction.studentName ?? 'Unknown'}',
                            style: theme.textTheme.titleSmall,
                          ),
                        ],
                      ),
                      if (extraction.studentId != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.badge_outlined,
                                color: theme.colorScheme.outline, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'ID: ${extraction.studentId}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        '${extraction.answers.length} answers extracted',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Answer list
              Expanded(
                child: extraction.answers.isEmpty
                    ? Center(
                        child: Text(
                          'No answers extracted',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: extraction.answers.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final answer = extraction.answers[index];
                          final isLowConfidence = answer.needsReview;

                          return Container(
                            color: isLowConfidence
                                ? Colors.orange.withValues(alpha: 0.05)
                                : null,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isLowConfidence
                                    ? Colors.orange.withValues(alpha: 0.15)
                                    : theme.colorScheme.primaryContainer,
                                child: Text(
                                  '${answer.questionNumber}',
                                  style: TextStyle(
                                    color: isLowConfidence
                                        ? Colors.orange
                                        : theme.colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                answer.answer.isEmpty ? '—' : answer.answer,
                              ),
                              subtitle: Text(
                                isLowConfidence
                                    ? 'Low confidence — tap to edit'
                                    : 'Confidence: ${(answer.confidence * 100).toStringAsFixed(0)}%',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isLowConfidence
                                      ? Colors.orange
                                      : theme.colorScheme.outline,
                                ),
                              ),
                              trailing: isLowConfidence
                                  ? const Icon(Icons.warning_amber_rounded,
                                      color: Colors.orange)
                                  : null,
                              onTap: () =>
                                  _showEditDialog(context, ref, answer.questionNumber, answer.answer),
                            ),
                          );
                        },
                      ),
              ),
              // Grade button
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton.icon(
                    onPressed: () => _grade(context, ref),
                    icon: const Icon(Icons.grading),
                    label: const Text('Grade'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showEditDialog(
    BuildContext context,
    WidgetRef ref,
    int questionNumber,
    String currentAnswer,
  ) async {
    final controller = TextEditingController(text: currentAnswer);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Answer – Q$questionNumber'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Answer'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) {
      ref.read(ocrNotifierProvider.notifier).updateAnswer(questionNumber, result);
    }
  }

  void _grade(BuildContext context, WidgetRef ref) {
    final template = ref.read(selectedTemplateProvider);
    final extraction = ref.read(ocrNotifierProvider).valueOrNull;

    if (template == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No template selected')),
      );
      return;
    }

    if (extraction == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No extraction data available')),
      );
      return;
    }

    ref.read(gradingNotifierProvider.notifier).grade(
          template: template,
          extraction: extraction,
        );

    context.push('/scan/result');
  }
}
