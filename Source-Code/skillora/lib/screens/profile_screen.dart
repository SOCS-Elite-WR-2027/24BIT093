import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/skillora_controller.dart';
import '../theme/app_theme.dart';
import 'summary_screen.dart';

/// Profile tab with community summary access, copyable report, and local data tools.
class ProfileScreen extends StatelessWidget {
  final SkilloraController controller;

  const ProfileScreen({super.key, required this.controller});

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset sample data?'),
        content: const Text(
          'This will replace current local records with the initial neighbourhood sample directory.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.resetSampleData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sample data restored.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Summary')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header profile card (no login required)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.softPurple,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.groups_rounded,
                      size: 32,
                      color: AppColors.primaryPurple,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Skillora Resident',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Offline mode · No login required',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Quick snapshot
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MiniStat(label: 'Members', value: '${controller.totalMembers}'),
                  _MiniStat(label: 'Skills', value: '${controller.totalSkills}'),
                  _MiniStat(label: 'Requests', value: '${controller.totalRequests}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Actions
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.summarize_outlined, color: AppColors.primaryPurple),
                  title: const Text('View Community Summary', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Skills by category, neighbourhood & request status'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SummaryScreen(controller: controller),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.copy_rounded, color: AppColors.primaryPurple),
                  title: const Text('Copy Summary Report', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Share a plain-text directory snapshot'),
                  onTap: () async {
                    await Clipboard.setData(
                      ClipboardData(text: controller.buildSummaryText()),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Summary report copied!')),
                    );
                  },
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.restart_alt_rounded, color: AppColors.primaryPurple),
                  title: const Text('Reset Sample Data', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Restore default neighbourhood records'),
                  onTap: () => _confirmReset(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // About card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'About Skillora',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Skillora – Community Skill Directory helps neighbours discover local skills, share availability, and track community requests. All records are stored privately on this device using SharedPreferences.',
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.45),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Version 1.0.0 · Local Offline Storage',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryPurple),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;

  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryPurple,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    );
  }
}
