import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:assessment_scanner/features/camera/providers/camera_provider.dart';

class CameraScreen extends ConsumerWidget {
  const CameraScreen({super.key});

  Future<void> _pickImage(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    dev.log('[CAP] _pickImage start source=${source.name}', name: 'scan');
    final picker = ImagePicker();
    final XFile? xFile;
    try {
      xFile = await picker.pickImage(source: source, imageQuality: 90);
    } on PlatformException catch (e) {
      dev.log('[CAP] PlatformException code=${e.code} msg=${e.message}', name: 'scan');
      if (context.mounted) {
        final isPermission = e.code == 'camera_access_denied' ||
            e.code == 'photo_access_denied';
        final message = isPermission
            ? 'Permission denied. Enable camera/photos for Assessment Scanner in Settings.'
            : 'Could not open ${source == ImageSource.camera ? "camera" : "gallery"}: ${e.message ?? e.code}';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
      return;
    }
    dev.log(
      '[CAP] pickImage returned xFile=${xFile == null ? "NULL" : xFile.path}',
      name: 'scan',
    );
    if (xFile == null) return;

    final bytes = await xFile.readAsBytes();
    dev.log('[CAP] readAsBytes len=${bytes.length}', name: 'scan');
    ref.read(capturedImageProvider.notifier).setImage(bytes);
    // Clear previous enhanced image so the preview starts fresh
    ref.read(enhancedImageProvider.notifier).clear();
    dev.log(
      '[CAP] after setImage, provider state len=${ref.read(capturedImageProvider)?.length ?? -1}',
      name: 'scan',
    );

    if (context.mounted) {
      dev.log('[CAP] navigating to /scan/preview', name: 'scan');
      context.push('/scan/preview');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Assessment')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.camera_alt_outlined,
                size: 96,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'Capture Assessment',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Take a photo or choose an image from your gallery to get started.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () =>
                      _pickImage(context, ref, ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Take Photo'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _pickImage(context, ref, ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Choose from Gallery'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
