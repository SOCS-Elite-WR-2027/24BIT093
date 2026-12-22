import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/skillora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';

/// Organized summary of current community skills and requests.
class SummaryScreen extends StatelessWidget {
  final SkilloraController controller;

  const SummaryScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final byCategory = controller.skillsByCategory;
        final byNeighbourhood = controller.skillsByNeighbourhood;
        final maxCat = byCategory.isEmpty ? 1 : byCategory.first.value;
        final maxHood = byNeighbourhood.isEmpty ? 1 : byNeighbourhood.first.value;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Community Summary'),
            actions: [
              IconButton(
                tooltip: 'Copy Summary',
                icon: const Icon(Icons.copy_rounded, color: AppColors.primaryPurple),
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: controller.buildSummaryText()),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Summary copied to clipboard!')),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Members',
                      value: '${controller.totalMembers}',
                      icon: Icons.people_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Skills',
                      value: '${controller.totalSkills}',
                      icon: Icons.build_circle_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Open Requests',
                      value: '${controller.openRequestsCount}',
                      icon: Icons.radio_button_checked,
                      iconColor: AppColors.openBlue,
                      iconBackground: AppColors.openBlueBg,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'In Progress',
                      value: '${controller.inProgressRequestsCount}',
                      icon: Icons.timelapse_rounded,
                      iconColor: AppColors.progressAmber,
                      iconBackground: AppColors.progressAmberBg,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Skills by category
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Skills by Category',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (byCategory.isEmpty)
                        const Text(
                          'No skills registered yet.',
                          style: TextStyle(color: AppColors.textMuted),
                        )
                      else
                        for (final entry in byCategory) ...[
                          _BarRow(
                            label: entry.key,
                            count: entry.value,
                            ratio: entry.value / maxCat,
                            color: AppColors.primaryPurple,
                          ),
                          const SizedBox(height: 10),
                        ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Skills by neighbourhood
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Skills by Neighbourhood',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (byNeighbourhood.isEmpty)
                        const Text(
                          'No neighbourhoods recorded yet.',
                          style: TextStyle(color: AppColors.textMuted),
                        )
                      else
                        for (final entry in byNeighbourhood) ...[
                          _BarRow(
                            label: entry.key,
                            count: entry.value,
                            ratio: entry.value / maxHood,
                            color: AppColors.deepPurple,
                          ),
                          const SizedBox(height: 10),
                        ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Requests status summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Requests Overview',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SummaryLine(label: 'Open', value: '${controller.openRequestsCount}'),
                      const Divider(height: 18),
                      _SummaryLine(
                        label: 'In Progress',
                        value: '${controller.inProgressRequestsCount}',
                      ),
                      const Divider(height: 18),
                      _SummaryLine(
                        label: 'Completed',
                        value: '${controller.completedRequestsCount}',
                      ),
                      const Divider(height: 18),
                      _SummaryLine(
                        label: 'Total Requests',
                        value: '${controller.totalRequests}',
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: controller.buildSummaryText()),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Summary report copied to clipboard!')),
                  );
                },
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy Summary Text'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BarRow extends StatelessWidget {
  final String label;
  final int count;
  final double ratio;
  final Color color;

  const _BarRow({
    required this.label,
    required this.count,
    required this.ratio,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            Text('$count', style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: AppColors.lightGreyBg,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _SummaryLine extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _SummaryLine({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 14,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      color: AppColors.textDark,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}
