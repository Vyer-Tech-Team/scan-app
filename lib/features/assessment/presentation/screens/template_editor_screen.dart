import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';
import 'package:assessment_scanner/features/assessment/providers/assessment_provider.dart';
import 'package:assessment_scanner/features/assessment/widgets/question_editor_widget.dart';

const _uuid = Uuid();

final _zoneColors = [
  Colors.blue.shade100,
  Colors.green.shade100,
  Colors.orange.shade100,
  Colors.purple.shade100,
  Colors.red.shade100,
  Colors.teal.shade100,
];

class TemplateEditorScreen extends ConsumerStatefulWidget {
  final String? templateId;

  /// Pre-populated template used when arriving from the scan flow.
  /// When set and [templateId] is null, the editor opens as if the user
  /// is creating a new template, but with all fields pre-filled.
  final AssessmentTemplate? initialTemplate;

  const TemplateEditorScreen({
    super.key,
    this.templateId,
    this.initialTemplate,
  });

  @override
  ConsumerState<TemplateEditorScreen> createState() => _TemplateEditorScreenState();
}

class _TemplateEditorScreenState extends ConsumerState<TemplateEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _subjectController;

  GradingScheme _gradingScheme = GradingScheme.simple;
  List<TemplateZone> _zones = [];
  List<Question> _questions = [];

  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _subjectController = TextEditingController();
    _loadTemplate();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subjectController.dispose();
    super.dispose();
  }

  Future<void> _loadTemplate() async {
    AssessmentTemplate? template;
    if (widget.templateId != null) {
      template = await ref
          .read(assessmentNotifierProvider.notifier)
          .getById(widget.templateId!);
    } else if (widget.initialTemplate != null) {
      template = widget.initialTemplate;
    }
    if (template != null && mounted) {
      setState(() {
        _nameController.text = template!.name;
        _subjectController.text = template.subject;
        _gradingScheme = template.gradingScheme;
        _zones = List.from(template.zones);
        _questions = List.from(template.questions);
      });
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final now = DateTime.now();
    final template = AssessmentTemplate(
      id: widget.templateId ?? _uuid.v4(),
      name: _nameController.text.trim(),
      subject: _subjectController.text.trim(),
      zones: _zones,
      questions: _questions,
      gradingScheme: _gradingScheme,
      gradeThresholds: const {
        'A': 90.0,
        'B': 80.0,
        'C': 70.0,
        'D': 60.0,
        'F': 0.0,
      },
      createdAt: now,
      updatedAt: now,
    );

    try {
      await ref.read(assessmentNotifierProvider.notifier).save(template);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _addZone() {
    setState(() {
      _zones.add(TemplateZone(
        id: _uuid.v4(),
        type: ZoneType.header,
        label: 'Zone ${_zones.length + 1}',
        rect: const ZoneRect(left: 0, top: 0, width: 1, height: 0.1),
      ));
    });
  }

  void _deleteZone(int index) {
    setState(() => _zones.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.templateId == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? 'New Template' : 'Edit Template'),
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
            )
          else
            TextButton(
              onPressed: _save,
              child: const Text('Save'),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Name
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Template Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                  ),
                  const SizedBox(height: 16),

                  // Subject
                  TextFormField(
                    controller: _subjectController,
                    decoration: const InputDecoration(
                      labelText: 'Subject',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Subject is required' : null,
                  ),
                  const SizedBox(height: 20),

                  // Grading Scheme
                  Text('Grading Scheme', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SegmentedButton<GradingScheme>(
                    segments: const [
                      ButtonSegment(value: GradingScheme.simple, label: Text('Simple')),
                      ButtonSegment(value: GradingScheme.weighted, label: Text('Weighted')),
                    ],
                    selected: {_gradingScheme},
                    onSelectionChanged: (val) => setState(() => _gradingScheme = val.first),
                  ),
                  const SizedBox(height: 24),

                  // Zones
                  Row(
                    children: [
                      Text('Zones (${_zones.length})', style: Theme.of(context).textTheme.titleMedium),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: _addZone,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Zone'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_zones.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'No zones defined. Zones help the OCR locate areas of the assessment.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                      ),
                    )
                  else
                    ..._zones.asMap().entries.map((entry) {
                      final index = entry.key;
                      final zone = entry.value;
                      final color = _zoneColors[index % _zoneColors.length];
                      return Card(
                        color: color,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          leading: Icon(
                            zone.type == ZoneType.header
                                ? Icons.person_outline
                                : zone.type == ZoneType.mcq
                                    ? Icons.radio_button_checked
                                    : Icons.short_text,
                          ),
                          title: Text(zone.label),
                          subtitle: Text(zone.type.name),
                          trailing: IconButton(
                            onPressed: () => _deleteZone(index),
                            icon: const Icon(Icons.delete_outline),
                            color: Colors.red,
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 24),

                  // Questions
                  QuestionEditorWidget(
                    questions: _questions,
                    onChanged: (updated) => setState(() => _questions = updated),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }
}
