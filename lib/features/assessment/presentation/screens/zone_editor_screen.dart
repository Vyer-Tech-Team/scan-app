import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/providers/assessment_provider.dart';
import 'package:assessment_scanner/features/assessment/widgets/zone_rect_painter.dart';

class ZoneEditorScreen extends ConsumerStatefulWidget {
  final String templateId;

  const ZoneEditorScreen({super.key, required this.templateId});

  @override
  ConsumerState<ZoneEditorScreen> createState() => _ZoneEditorScreenState();
}

class _ZoneEditorScreenState extends ConsumerState<ZoneEditorScreen> {
  Uint8List? _referenceImageBytes;
  Size _imageSize = const Size(1, 1);
  String? _selectedZoneId;
  bool _saving = false;

  AssessmentTemplate? _template;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadTemplate());
  }

  Future<void> _loadTemplate() async {
    final result =
        await ref.read(assessmentNotifierProvider.notifier).getById(widget.templateId);
    if (mounted) {
      setState(() => _template = result);
    }
  }

  Future<void> _pickReferenceImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final bytes = await picked.readAsBytes();

    // Decode image to get natural size
    final decoded = await decodeImageFromList(bytes);
    final imageSize =
        Size(decoded.width.toDouble(), decoded.height.toDouble());

    if (mounted) {
      setState(() {
        _referenceImageBytes = bytes;
        _imageSize = imageSize;
      });
    }
  }

  Future<void> _save() async {
    if (_template == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(assessmentNotifierProvider.notifier).save(_template!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Template saved')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _onTapZone(Offset localPosition, Size canvasSize) {
    final template = _template;
    if (template == null) return;

    final scaleX = _imageSize.width / canvasSize.width;
    final scaleY = _imageSize.height / canvasSize.height;
    final imageX = localPosition.dx * scaleX;
    final imageY = localPosition.dy * scaleY;

    for (final zone in template.zones) {
      final rect = Rect.fromLTWH(
        zone.rect.left,
        zone.rect.top,
        zone.rect.width,
        zone.rect.height,
      );
      if (rect.contains(Offset(imageX, imageY))) {
        setState(() => _selectedZoneId = zone.id);
        return;
      }
    }
    setState(() => _selectedZoneId = null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_template?.name ?? 'Zone Editor'),
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              onPressed: _template != null ? _save : null,
              child: const Text('Save'),
            ),
        ],
      ),
      body: _template == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Zone legend
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      _LegendChip(color: Colors.blue, label: 'Header'),
                      const SizedBox(width: 8),
                      _LegendChip(color: Colors.green, label: 'MCQ'),
                      const SizedBox(width: 8),
                      _LegendChip(
                          color: Colors.orange, label: 'Short Answer'),
                    ],
                  ),
                ),
                // Image with zone overlay
                Expanded(
                  child: _referenceImageBytes == null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.image_outlined,
                                size: 72,
                                color: theme.colorScheme.outline,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No reference image loaded',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Load an image to preview zones.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.outline,
                                ),
                              ),
                            ],
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            return GestureDetector(
                              onTapDown: (details) => _onTapZone(
                                details.localPosition,
                                Size(constraints.maxWidth,
                                    constraints.maxHeight),
                              ),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.memory(
                                    _referenceImageBytes!,
                                    fit: BoxFit.contain,
                                  ),
                                  CustomPaint(
                                    painter: ZoneRectPainter(
                                      zones: _template!.zones,
                                      selectedZoneId: _selectedZoneId,
                                      imageSize: _imageSize,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                // Selected zone info
                if (_selectedZoneId != null)
                  _SelectedZoneInfo(
                    zone: _template!.zones
                        .firstWhere((z) => z.id == _selectedZoneId),
                  ),
                // Load image button
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: OutlinedButton.icon(
                      onPressed: _pickReferenceImage,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Load Reference Image'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendChip({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.3),
            border: Border.all(color: color, width: 1.5),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _SelectedZoneInfo extends StatelessWidget {
  final TemplateZone zone;

  const _SelectedZoneInfo({required this.zone});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.crop_free, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${zone.label} (${zone.type.name})',
              style: theme.textTheme.bodyMedium,
            ),
          ),
          Text(
            '${zone.rect.width.toStringAsFixed(0)}×${zone.rect.height.toStringAsFixed(0)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}
