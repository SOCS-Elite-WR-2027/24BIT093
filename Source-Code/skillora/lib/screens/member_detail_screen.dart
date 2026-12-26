import 'package:flutter/material.dart';
import '../models/community_member.dart';
import '../state/skillora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_surface_card.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/skill_card.dart';
import 'skill_detail_screen.dart';

/// Displays a member's details and all skills they have registered.
class MemberDetailScreen extends StatelessWidget {
  final CommunityMember member;
  final SkilloraController controller;

  const MemberDetailScreen({
    super.key,
    required this.member,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(member.name)),
      body: SingleChildScrollView(
        child: ResponsiveContainer(
          bottomPadding: 28,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                      alignment: Alignment.center,
                      child: Text(
                        member.initials,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 15,
                                color: AppColors.primaryPurple,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  member.neighbourhood,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                          if (member.contactInfo.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.call_outlined,
                                  size: 15,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    member.contactInfo,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SectionHeader(title: 'Registered Skills (${member.skills.length})'),
              const SizedBox(height: 10),
              ResponsiveCardGrid(
                children: member.skills.map((skill) {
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
            ],
          ),
        ),
      ),
    );
  }
}
