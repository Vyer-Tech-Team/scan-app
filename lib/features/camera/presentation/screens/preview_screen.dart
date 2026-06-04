import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:assessment_scanner/core/utils/image_processing.dart';
import 'package:assessment_scanner/features/camera/providers/camera_provider.dart';
import 'package:assessment_scanner/shared/widgets/loading_overlay.dart';

class PreviewScreen extends ConsumerStatefulWidget {
  const PreviewScreen({super.key});

  @override
  ConsumerState<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends ConsumerState<PreviewScreen> {
  bool _enhancing = false;

  Future<void> _enhance() async {
    final imageBytes = ref.read(capturedImageProvider);
    if (imageBytes == null) return;

    setState(() => _enhancing = true);
    try {
      final enhanced = await ImageProcessing.enhance(imageBytes);
      ref.read(enhancedImageProvider.notifier).setImage(enhanced);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Enhancement failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _enhancing = false);
    }
  }

  void _continue() {
    final enhanced = ref.read(enhancedImageProvider);
    final captured = ref.read(capturedImageProvider);

    // If not yet enhanced, use the captured image as-is
    if (enhanced == null && captured != null) {
      ref.read(enhancedImageProvider.notifier).setImage(captured);
    }

    context.push('/scan/select-template');
  }

  @override
  Widget build(BuildContext context) {
    final capturedBytes = ref.watch(capturedImageProvider);
    final enhancedBytes = ref.watch(enhancedImageProvider);

    // Display enhanced image if available, otherwise show original
    final displayBytes = enhancedBytes ?? capturedBytes;

    dev.log(
      '[PREVIEW] build captured=${capturedBytes?.length ?? -1} '
      'enhanced=${enhancedBytes?.length ?? -1}',
      name: 'scan',
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Preview')),
      body: LoadingOverlay(
        isLoading: _enhancing,
        message: 'Enhancing image…',
        child: Column(
          children: [
            Expanded(
              child: displayBytes == null
                  ? const Center(child: Text('No image captured'))
                  : InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 5.0,
                      child: Center(
                        child: Image.memory(
                          displayBytes,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
            ),
            if (enhancedBytes != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'Image enhanced',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                  ],
                ),
              ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _enhancing ? null : _enhance,
                        icon: const Icon(Icons.auto_fix_high),
                        label: const Text('Enhance'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: displayBytes == null || _enhancing
                            ? null
                            : _continue,
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Continue'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
