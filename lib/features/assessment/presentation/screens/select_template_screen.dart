import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:assessment_scanner/features/assessment/providers/assessment_provider.dart';
import 'package:assessment_scanner/features/camera/providers/camera_provider.dart';
import 'package:assessment_scanner/features/ocr/providers/ocr_provider.dart';

class SelectTemplateScreen extends ConsumerWidget {
  const SelectTemplateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templatesAsync = ref.watch(assessmentNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Template'),
      ),
      body: templatesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text('Error loading templates: $error'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => ref.invalidate(assessmentNotifierProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (templates) {
          if (templates.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.description_outlined,
                      size: 72, color: Theme.of(context).colorScheme.outline),
                  const SizedBox(height: 16),
                  Text('No templates available',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Create a template first before scanning.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.go('/templates/new'),
                    child: const Text('Create Template'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: templates.length,
            itemBuilder: (context, index) {
              final template = templates[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      template.name.isNotEmpty
                          ? template.name[0].toUpperCase()
                          : '?',
                    ),
                  ),
                  title: Text(template.name),
                  subtitle: Text(
                      '${template.subject} • ${template.questions.length} questions'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    // Store selected template
                    ref
                        .read(selectedTemplateProvider.notifier)
                        .select(template);

                    // Read enhanced image bytes
                    final imageBytes = ref.read(enhancedImageProvider);
                    if (imageBytes == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text(
                                'No image found. Please go back and capture an image.')),
                      );
                      return;
                    }

                    // Start OCR processing
                    await ref
                        .read(ocrNotifierProvider.notifier)
                        .processImage(
                          imageBytes: imageBytes,
                          template: template,
                        );

                    if (context.mounted) {
                      context.push('/scan/review');
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
