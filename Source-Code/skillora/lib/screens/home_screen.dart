import 'package:flutter/material.dart';
import '../state/skillora_controller.dart';
import '../theme/app_theme.dart';
import '../utilities/responsive.dart';
import '../widgets/app_surface_card.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/skill_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_badge.dart';
import 'request_form_screen.dart';
import 'skill_detail_screen.dart';
import 'skill_form_screen.dart';
import 'summary_screen.dart';

/// Home Dashboard with clean white background, purple hero card, and responsive KPIs.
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
    final recentSkills = controller.skills.take(4).toList();
    final recentRequests = controller.requests.take(3).toList();
    final statCols = Responsive.statColumns(context);

    final stats = [
      StatCard(
        label: 'Community Members',
        value: '${controller.totalMembers}',
        icon: Icons.people_rounded,
      ),
      StatCard(
        label: 'Registered Skills',
        value: '${controller.totalSkills}',
        icon: Icons.handyman_rounded,
      ),
      StatCard(
        label: 'Total Requests',
        value: '${controller.totalRequests}',
        icon: Icons.assignment_rounded,
        iconColor: AppColors.openBlue,
        iconBackground: AppColors.openBlueBg,
      ),
      StatCard(
        label: 'Completed Needs',
        value: '${controller.completedRequestsCount}',
        icon: Icons.check_circle_rounded,
        iconColor: AppColors.completedGreen,
        iconBackground: AppColors.completedGreenBg,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: AppDecorations.heroGradient,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(Icons.hub_rounded, color: AppColors.white, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('Skillora'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'View Summary',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.softPurple,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.bar_chart_rounded, color: AppColors.primaryPurple, size: 21),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SummaryScreen(controller: controller),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.initialize,
        color: AppColors.primaryPurple,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ResponsiveContainer(
            bottomPadding: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Modern purple hero banner with subtle decorative glow circles
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppDecorations.heroGradient,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x336D28D9),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -28,
                          top: -32,
                          child: Container(
                            width: 132,
                            height: 132,
                            decoration: const BoxDecoration(
                              color: Color(0x1FFFFFFF),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 48,
                          bottom: -44,
                          child: Container(
                            width: 110,
                            height: 110,
                            decoration: const BoxDecoration(
                              color: Color(0x14FFFFFF),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0x28FFFFFF),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'Community Skill Directory',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Connect & help your neighbourhood',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                  letterSpacing: -0.3,
                                  color: AppColors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Discover local skills, share abilities, and coordinate community needs offline.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.softPurple,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.white,
                                      foregroundColor: AppColors.primaryPurple,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 12,
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => SkillFormScreen(controller: controller),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.add_rounded, size: 18),
                                    label: const Text('Add Skill'),
                                  ),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.white,
                                      side: const BorderSide(color: Color(0x88FFFFFF)),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 12,
                                      ),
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
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Responsive KPI Grid (2 cols phone, 4 cols tablet)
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

                // Summary shortcut card
                AppSurfaceCard(
                  color: AppColors.lightLavender,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SummaryScreen(controller: controller),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: AppColors.softPurple),
                        ),
                        child: const Icon(
                          Icons.summarize_rounded,
                          color: AppColors.primaryPurple,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Community Summary Report',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${controller.openRequestsCount} open · ${controller.inProgressRequestsCount} in progress · ${controller.completedRequestsCount} completed',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.primaryPurple),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Recent Skills
                SectionHeader(
                  title: 'Recent Skills',
                  actionLabel: 'See all',
                  onAction: () => onSelectTab(1),
                ),
                const SizedBox(height: 10),
                ResponsiveCardGrid(
                  children: recentSkills.map((skill) {
                    return SkillCard(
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
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Community Requests Preview
                SectionHeader(
                  title: 'Community Requests',
                  actionLabel: 'Manage',
                  onAction: () => onSelectTab(2),
                ),
                const SizedBox(height: 10),
                AppSurfaceCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (int i = 0; i < recentRequests.length; i++) ...[
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          title: Text(
                            recentRequests[i].title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                          subtitle: Text(
                            '${recentRequests[i].requestedBy} · ${recentRequests[i].neighbourhood}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
