import 'package:flutter/material.dart';
import '../state/skillora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/skill_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_badge.dart';
import 'request_form_screen.dart';
import 'skill_detail_screen.dart';
import 'skill_form_screen.dart';
import 'summary_screen.dart';

/// Home Dashboard showing community members, skills, requests, and quick actions.
class HomeScreen extends StatelessWidget {
  final SkilloraController controller;
  final ValueChanged<int> onSelectTab;

  const HomeScreen({
    super.key,
    required this.controller,
    required this.onSelectTab,
  });

  @override
  Widget build(BuildContext context) {
    final recentSkills = controller.skills.take(3).toList();
    final recentRequests = controller.requests.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primaryPurple,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.hub_rounded, color: AppColors.white, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('Skillora'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'View Summary',
            icon: const Icon(Icons.bar_chart_rounded, color: AppColors.primaryPurple),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SummaryScreen(controller: controller),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.initialize,
        color: AppColors.primaryPurple,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Purple welcome banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryPurple, AppColors.deepPurple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Community Skill Directory',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.softPurple,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Connect & help your neighbourhood',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Discover local skills, share abilities, and track community needs offline.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.softPurple,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.white,
                            foregroundColor: AppColors.primaryPurple,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SkillFormScreen(controller: controller),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add Skill'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.white,
                            side: const BorderSide(color: AppColors.softPurple),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RequestFormScreen(controller: controller),
                              ),
                            );
                          },
                          icon: const Icon(Icons.campaign_outlined, size: 18),
                          label: const Text('New Request'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Dashboard KPI cards
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Community Members',
                    value: '${controller.totalMembers}',
                    icon: Icons.people_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: 'Registered Skills',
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
                    label: 'Total Requests',
                    value: '${controller.totalRequests}',
                    icon: Icons.assignment_rounded,
                    iconColor: AppColors.openBlue,
                    iconBackground: AppColors.openBlueBg,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: 'Completed Needs',
                    value: '${controller.completedRequestsCount}',
                    icon: Icons.check_circle_rounded,
                    iconColor: AppColors.completedGreen,
                    iconBackground: AppColors.completedGreenBg,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Summary shortcut card
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.softPurple,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.summarize_rounded, color: AppColors.primaryPurple),
                ),
                title: const Text(
                  'Community Summary Report',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                subtitle: Text(
                  '${controller.openRequestsCount} open · ${controller.inProgressRequestsCount} in progress · ${controller.completedRequestsCount} completed',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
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
            ),
            const SizedBox(height: 22),

            // Recent Skills
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Skills',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                TextButton(
                  onPressed: () => onSelectTab(1),
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final skill in recentSkills) ...[
              SkillCard(
                skill: skill,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SkillDetailScreen(
                        skillId: skill.id,
                        controller: controller,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 12),

            // Active Requests Preview
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Community Requests',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                TextButton(
                  onPressed: () => onSelectTab(2),
                  child: const Text('Manage'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Card(
              child: Column(
                children: [
                  for (int i = 0; i < recentRequests.length; i++) ...[
                    ListTile(
                      title: Text(
                        recentRequests[i].title,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${recentRequests[i].requestedBy} · ${recentRequests[i].neighbourhood}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                      trailing: StatusBadge(status: recentRequests[i].status),
                      onTap: () => onSelectTab(2),
                    ),
                    if (i < recentRequests.length - 1)
                      const Divider(height: 1, indent: 16, endIndent: 16),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
