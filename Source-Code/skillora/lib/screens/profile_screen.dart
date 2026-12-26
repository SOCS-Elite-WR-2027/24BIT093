import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/skillora_controller.dart';
import '../theme/app_theme.dart';
import '../utilities/app_constants.dart';
import '../utilities/app_dialogs.dart';
import '../widgets/app_surface_card.dart';
import '../widgets/responsive_container.dart';
import 'summary_screen.dart';

/// Profile tab with community summary access, copyable report, and local data tools.
class ProfileScreen extends StatelessWidget {
  final SkilloraController controller;

  const ProfileScreen({super.key, required this.controller});

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await AppDialogs.confirmAction(
      context,
      title: 'Reset sample data?',
      message:
          'This will replace current local records with the initial neighbourhood sample directory.',
      confirmLabel: 'Reset',
    );
    if (confirmed) {
      await controller.resetSampleData();
      if (!context.mounted) return;
      AppDialogs.showSnackBar(context, 'Sample data restored.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Summary')),
      body: SingleChildScrollView(
        child: ResponsiveContainer(
          bottomPadding: 28,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Clean purple resident banner card
              AppSurfaceCard(
                color: AppColors.lightLavender,
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: AppDecorations.heroGradient,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.groups_rounded,
                        size: 32,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Skillora Resident',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Offline mode · No login required',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Quick snapshot
              AppSurfaceCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _MiniStat(label: 'Members', value: '${controller.totalMembers}'),
                    const SizedBox(height: 36, child: VerticalDivider(width: 1)),
                    _MiniStat(label: 'Skills', value: '${controller.totalSkills}'),
                    const SizedBox(height: 36, child: VerticalDivider(width: 1)),
                    _MiniStat(label: 'Requests', value: '${controller.totalRequests}'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Actions
              AppSurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _ActionTile(
                      icon: Icons.summarize_outlined,
                      title: 'View Community Summary',
                      subtitle: 'Skills by category, neighbourhood & request status',
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.primaryPurple),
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
                    _ActionTile(
                      icon: Icons.copy_rounded,
                      title: 'Copy Summary Report',
                      subtitle: 'Share a plain-text directory snapshot',
                      onTap: () async {
                        await Clipboard.setData(
                          ClipboardData(text: controller.buildSummaryText()),
                        );
                        if (!context.mounted) return;
                        AppDialogs.showSnackBar(context, 'Summary report copied!');
                      },
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _ActionTile(
                      icon: Icons.restart_alt_rounded,
                      title: 'Reset Sample Data',
                      subtitle: 'Restore default neighbourhood records',
                      onTap: () => _confirmReset(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // About card
              AppSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'About ${AppConstants.appName}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Skillora – Community Skill Directory helps neighbours discover local skills, share availability, and track community requests. All records are stored privately on this device using SharedPreferences.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.softPurple,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Version ${AppConstants.appVersion} · Local Offline Storage',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryPurple,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.softPurple,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primaryPurple, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
      ),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: trailing,
      onTap: onTap,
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
            fontSize: 23,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryPurple,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
