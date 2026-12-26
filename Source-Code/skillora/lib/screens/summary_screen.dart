import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/skillora_controller.dart';
import '../theme/app_theme.dart';
import '../utilities/app_dialogs.dart';
import '../utilities/responsive.dart';
import '../widgets/app_surface_card.dart';
import '../widgets/responsive_container.dart';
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
        final statCols = Responsive.statColumns(context);

        final stats = [
          StatCard(
            label: 'Members',
            value: '${controller.totalMembers}',
            icon: Icons.people_rounded,
          ),
          StatCard(
            label: 'Skills',
            value: '${controller.totalSkills}',
            icon: Icons.handyman_rounded,
          ),
          StatCard(
            label: 'Open Requests',
            value: '${controller.openRequestsCount}',
            icon: Icons.radio_button_checked,
            iconColor: AppColors.openBlue,
            iconBackground: AppColors.openBlueBg,
          ),
          StatCard(
            label: 'In Progress',
            value: '${controller.inProgressRequestsCount}',
            icon: Icons.timelapse_rounded,
            iconColor: AppColors.progressAmber,
            iconBackground: AppColors.progressAmberBg,
          ),
        ];

        Future<void> copyReport() async {
          await Clipboard.setData(
            ClipboardData(text: controller.buildSummaryText()),
          );
          if (!context.mounted) return;
          AppDialogs.showSnackBar(context, 'Summary report copied to clipboard!');
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Community Summary'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton(
                  tooltip: 'Copy Summary',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.softPurple,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.copy_rounded, color: AppColors.primaryPurple, size: 20),
                  onPressed: copyReport,
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: ResponsiveContainer(
              bottomPadding: 28,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (statCols == 4)
                    Row(
                      children: [
                        for (int i = 0; i < stats.length; i++) ...[
                          Expanded(child: stats[i]),
                          if (i < stats.length - 1) const SizedBox(width: 12),
                        ],
                      ],
                    )
                  else ...[
                    Row(
                      children: [
                        Expanded(child: stats[0]),
                        const SizedBox(width: 12),
                        Expanded(child: stats[1]),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: stats[2]),
                        const SizedBox(width: 12),
                        Expanded(child: stats[3]),
                      ],
                    ),
                  ],
                  const SizedBox(height: 18),

                  ResponsiveCardGrid(
                    spacing: 14,
                    children: [
                      AppSurfaceCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Skills by Category',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 14),
                            if (byCategory.isEmpty)
                              Text(
                                'No skills registered yet.',
                                style: Theme.of(context).textTheme.bodySmall,
                              )
                            else
                              for (final entry in byCategory) ...[
                                _BarRow(
                                  label: entry.key,
                                  count: entry.value,
                                  ratio: entry.value / maxCat,
                                  color: AppColors.primaryPurple,
                                ),
                                const SizedBox(height: 12),
                              ],
                          ],
                        ),
                      ),
                      AppSurfaceCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Skills by Neighbourhood',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 14),
                            if (byNeighbourhood.isEmpty)
                              Text(
                                'No neighbourhoods recorded yet.',
                                style: Theme.of(context).textTheme.bodySmall,
                              )
                            else
                              for (final entry in byNeighbourhood) ...[
                                _BarRow(
                                  label: entry.key,
                                  count: entry.value,
                                  ratio: entry.value / maxHood,
                                  color: AppColors.accentPurple,
                                ),
                                const SizedBox(height: 12),
                              ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  AppSurfaceCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Requests Overview',
                          style: Theme.of(context).textTheme.titleMedium,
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
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: copyReport,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copy Summary Text'),
                  ),
                ],
              ),
            ),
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
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text('$count', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: AppColors.softPurple,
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
      color: bold ? AppColors.primaryPurple : AppColors.textDark,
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
