import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:assessment_scanner/features/assessment/providers/scan_provider.dart';
import 'package:assessment_scanner/features/assessment/repositories/assessment_repository.dart';
import 'package:assessment_scanner/features/assessment/services/scan_failure.dart';

class ScanTemplateScreen extends ConsumerStatefulWidget {
  const ScanTemplateScreen({super.key});

  @override
  ConsumerState<ScanTemplateScreen> createState() => _ScanTemplateScreenState();
}

class _ScanTemplateScreenState extends ConsumerState<ScanTemplateScreen> {
  Future<void> _pickAndScan(ImageSource source) async {
    dev.log('[SCAN-T] _pickAndScan source=${source.name}', name: 'scan');
    final picker = ImagePicker();
    final XFile? xFile;
    try {
      xFile = await picker.pickImage(source: source, imageQuality: 90);
    } on PlatformException catch (e) {
      dev.log('[SCAN-T] PlatformException code=${e.code}', name: 'scan');
      if (!mounted) return;
      final isPermission = e.code == 'camera_access_denied' ||
          e.code == 'photo_access_denied';
      final msg = isPermission
          ? 'Permission denied. Enable camera/photos for Assessment Scanner in Settings.'
          : 'Could not open ${source.name}: ${e.message ?? e.code}';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }
    if (xFile == null) return;
    final bytes = await xFile.readAsBytes();
    dev.log('[SCAN-T] readAsBytes len=${bytes.length}', name: 'scan');

    await ref.read(templateScanProvider.notifier).scan(bytes);

    if (!mounted) return;
    final state = ref.read(templateScanProvider);
    if (state.hasError) {
      final failure = state.error;
      final text = failure is ScanFailure
          ? failure.userMessage
          : 'Unexpected error: $failure';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
      return;
    }
    final template = state.value;
    if (template == null) return;
    dev.log('[SCAN-T] scan ok, questions=${template.questions.length}', name: 'scan');

    // Dedup: if a local template already exists for this test_id, reuse its
    // local id so saving updates the existing row instead of inserting a
    // duplicate that points at the same backend bank.
    var resolved = template;
    final testId = template.testId;
    if (testId != null && testId.isNotEmpty) {
      final repo = AssessmentRepository();
      final existing = await repo.getByTestId(testId);
      if (existing != null) {
        dev.log(
          '[SCAN-T] reusing local id ${existing.id} for testId=$testId',
          name: 'scan',
        );
        resolved = template.copyWith(id: existing.id, createdAt: existing.createdAt);
      }
    }

    if (!mounted) return;
    // Hand the extracted template off to the editor and clear our state.
    context.push('/templates/scan/review', extra: resolved);
    ref.read(templateScanProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(templateScanProvider);
    final isLoading = state.isLoading;
    return Scaffold(
      appBar: AppBar(title: const Text('Scan a Test')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.document_scanner_outlined,
                size: 96,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'Photograph a printed test',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                "We'll read the questions and correct answers, then drop you "
                'into the template editor to review.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
              ),
              const SizedBox(height: 40),
              if (isLoading)
                Column(
                  children: const [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Extracting questions…'),
                  ],
                )
              else ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _pickAndScan(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('Take Photo'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _pickAndScan(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Choose from Gallery'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
