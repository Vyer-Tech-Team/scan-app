import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:assessment_scanner/features/history/providers/history_provider.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String? _selectedTemplateId;

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(historyNotifierProvider);
    final theme = Theme.of(context);
    final dateFormat = DateFormat.yMd();

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
      ),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text('Error loading history: $error'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => ref.invalidate(historyNotifierProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (results) {
          if (results.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history,
                      size: 72, color: theme.colorScheme.outline),
                  const SizedBox(height: 16),
                  Text(
                    'No history yet',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Scan and grade assessments to see results here.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          // Build unique template list for filter dropdown
          final templateMap = <String, String>{};
          for (final r in results) {
            templateMap[r.templateId] = r.templateName;
          }

          final filtered = _selectedTemplateId == null
              ? results
              : results
                  .where((r) => r.templateId == _selectedTemplateId)
                  .toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Template filter dropdown
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: DropdownButtonFormField<String?>(
                  initialValue: _selectedTemplateId,
                  decoration: const InputDecoration(
                    labelText: 'Filter by Template',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All Templates'),
                    ),
                    ...templateMap.entries.map(
                      (e) => DropdownMenuItem<String?>(
                        value: e.key,
                        child: Text(e.value),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedTemplateId = value;
                    });
                  },
                ),
              ),

              // Stats card when filter is active
              if (_selectedTemplateId != null)
                _StatsCard(templateId: _selectedTemplateId!),

              // Results list
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No results for this template.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final result = filtered[index];
                          final percentage = result.percentage;
                          final Color scoreColor;
                          if (percentage >= 70) {
                            scoreColor = Colors.green;
                          } else if (percentage >= 50) {
                            scoreColor = Colors.orange;
                          } else {
                            scoreColor = Colors.red;
                          }

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    scoreColor.withValues(alpha: 0.15),
                                child: Text(
                                  result.letterGrade,
                                  style: TextStyle(
                                    color: scoreColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title:
                                  Text(result.studentName ?? 'Unknown Student'),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(result.templateName),
                                  Text(
                                    dateFormat.format(result.scannedAt),
                                    style:
                                        theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.outline,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Text(
                                '${percentage.toStringAsFixed(0)}%',
                                style:
                                    theme.textTheme.titleMedium?.copyWith(
                                  color: scoreColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              isThreeLine: true,
                              onTap: () =>
                                  context.push('/history/${result.id}'),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatsCard extends ConsumerWidget {
  final String templateId;

  const _StatsCard({required this.templateId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return FutureBuilder<Map<String, dynamic>>(
      future: ref
          .read(historyNotifierProvider.notifier)
          .getStatsForTemplate(templateId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: LinearProgressIndicator(),
          );
        }

        final stats = snapshot.data!;
        final count = stats['count'] as int? ?? 0;
        final avg = (stats['average'] as num?)?.toDouble() ?? 0.0;
        final min = (stats['min'] as num?)?.toDouble() ?? 0.0;
        final max = (stats['max'] as num?)?.toDouble() ?? 0.0;

        return Card(
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Statistics',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatItem(label: 'Count', value: '$count'),
                    _StatItem(
                        label: 'Average',
                        value: '${avg.toStringAsFixed(1)}%'),
                    _StatItem(
                        label: 'Min',
                        value: '${min.toStringAsFixed(1)}%'),
                    _StatItem(
                        label: 'Max',
                        value: '${max.toStringAsFixed(1)}%'),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(value,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        Text(label,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.outline)),
      ],
    );
  }
}
