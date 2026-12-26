import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../models/community_interactions.dart';
import '../../models/skill_entry.dart';
import '../../providers/app_services_provider.dart';
import '../../services/firebase_error_mapper.dart';
import '../../theme/app_theme.dart';
import '../../utilities/app_dialogs.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/responsive_container.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';

/// Administrator console (protected both in UI and strictly by firestore.rules).
class AdminDashboardScreen extends StatelessWidget {
  final AppUser currentUser;

  const AdminDashboardScreen({super.key, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    if (!currentUser.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Dashboard')),
        body: const EmptyState(
          icon: Icons.lock_outline_rounded,
          title: 'Access Denied',
          message: 'Only authorized administrators can access moderation tools.',
        ),
      );
    }

    final services = AppServicesProvider.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: SingleChildScrollView(
        child: ResponsiveContainer(
          bottomPadding: 28,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: StreamBuilder<List<AppUser>>(
                      stream: services.users.watchAllMembers(),
                      builder: (context, snap) => StatCard(
                        label: 'Registered Users',
                        value: snap.hasData ? '${snap.data!.length}' : '—',
                        icon: Icons.people_rounded,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StreamBuilder<List<SkillEntry>>(
                      stream: services.skills.watchAllSkills(),
                      builder: (context, snap) => StatCard(
                        label: 'Listed Skills',
                        value: snap.hasData ? '${snap.data!.length}' : '—',
                        icon: Icons.handyman_rounded,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const SectionHeader(title: 'Reported Posts & Skills'),
              const SizedBox(height: 10),
              StreamBuilder<List<ContentReport>>(
                stream: services.admin.watchReports(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.primaryPurple),
                    );
                  }
                  if (snap.hasError) {
                    return EmptyState(
                      icon: Icons.error_outline,
                      title: 'Could not load reports',
                      message: FirebaseErrorMapper.toMessage(snap.error!),
                    );
                  }
                  final reports = snap.data ?? [];
                  if (reports.isEmpty) {
                    return const EmptyState(
                      icon: Icons.verified_user_outlined,
                      title: 'No reports to review',
                      message: 'All community content is currently clear.',
                    );
                  }
                  return Column(
                    children: reports.map((report) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AppSurfaceCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Chip(label: Text('${report.targetType.toUpperCase()} REPORT')),
                                  Text(
                                    report.status.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryPurple,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                report.targetSummary,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Reason: ${report.reason}',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Reported by ${report.reporterName}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (report.status == 'open') ...[
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    OutlinedButton(
                                      onPressed: () => services.admin.dismissReport(report.id),
                                      child: const Text('Dismiss'),
                                    ),
                                    const SizedBox(width: 10),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.dangerRed,
                                      ),
                                      onPressed: () async {
                                        final ok = await AppDialogs.confirmAction(
                                          context,
                                          title: 'Remove content?',
                                          message:
                                              'Delete this reported ${report.targetType} permanently?',
                                          confirmLabel: 'Remove',
                                          isDestructive: true,
                                        );
                                        if (!ok) return;
                                        try {
                                          await services.admin.removeReportedContent(report);
                                          if (!context.mounted) return;
                                          AppDialogs.showSnackBar(
                                            context,
                                            'Reported content removed.',
                                          );
                                        } catch (e) {
                                          if (!context.mounted) return;
                                          AppDialogs.showSnackBar(
                                            context,
                                            FirebaseErrorMapper.toMessage(e),
                                          );
                                        }
                                      },
                                      child: const Text('Remove Content'),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
