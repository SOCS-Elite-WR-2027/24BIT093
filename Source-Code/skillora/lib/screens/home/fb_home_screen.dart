import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/app_user.dart';
import '../../models/community_post.dart';
import '../../models/skill_entry.dart';
import '../../providers/app_services_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/category_pill.dart';
import '../../widgets/responsive_container.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/user_avatar.dart';
import '../notifications/notifications_screen.dart';
import '../profile/member_profile_screen.dart';

/// Firebase-backed Home dashboard displaying real-time community stats & updates.
class FbHomeScreen extends StatelessWidget {
  final AppUser currentUser;
  final ValueChanged<int> onNavigateTab;

  const FbHomeScreen({
    super.key,
    required this.currentUser,
    required this.onNavigateTab,
  });

  @override
  Widget build(BuildContext context) {
    final services = AppServicesProvider.of(context);
    final firstName = currentUser.fullName.trim().split(' ').first;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: AppDecorations.heroGradient,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(Icons.hub_rounded, color: AppColors.white, size: 19),
            ),
            const SizedBox(width: 10),
            const Text('Skillora'),
          ],
        ),
        actions: [
          StreamBuilder<int>(
            stream: services.notifications.watchUnreadCount(currentUser.uid),
            builder: (context, snap) {
              final unread = snap.data ?? 0;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton(
                  tooltip: 'Notifications',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.softPurple,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: Badge(
                    isLabelVisible: unread > 0,
                    label: Text('$unread'),
                    child: const Icon(
                      Icons.notifications_outlined,
                      color: AppColors.primaryPurple,
                      size: 21,
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NotificationsScreen(currentUser: currentUser),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ResponsiveContainer(
          bottomPadding: 28,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Welcome hero
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: AppDecorations.heroGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x336D28D9),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, $firstName!',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      currentUser.neighbourhood.isEmpty
                          ? 'Discover trusted skills across your neighbourhood.'
                          : '${currentUser.neighbourhood} · Community Skill Directory',
                      style: const TextStyle(fontSize: 13, color: AppColors.softPurple),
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
                          ),
                          onPressed: () => onNavigateTab(1),
                          icon: const Icon(Icons.explore_rounded, size: 18),
                          label: const Text('Explore Skills'),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.white,
                            side: const BorderSide(color: Color(0x88FFFFFF)),
                          ),
                          onPressed: () => onNavigateTab(2),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Add a Skill'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Real-time counts from Firestore
              Row(
                children: [
                  Expanded(
                    child: StreamBuilder<List<AppUser>>(
                      stream: services.users.watchAllMembers(),
                      builder: (context, snap) => StatCard(
                        label: 'Registered Members',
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
              const SizedBox(height: 24),

              // Recently active members
              SectionHeader(
                title: 'Recently Active Members',
                actionLabel: 'Explore',
                onAction: () => onNavigateTab(1),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 112,
                child: StreamBuilder<List<AppUser>>(
                  stream: services.users.watchRecentMembers(limit: 10),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppColors.primaryPurple),
                      );
                    }
                    final members = snap.data ?? [];
                    if (members.isEmpty) {
                      return Center(
                        child: Text(
                          'No members yet.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      );
                    }
                    return ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: members.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) {
                        final member = members[i];
                        return SizedBox(
                          width: 92,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MemberProfileScreen(
                                    memberId: member.uid,
                                    currentUser: currentUser,
                                  ),
                                ),
                              );
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                UserAvatar(
                                  name: member.fullName,
                                  photoUrl: member.photoUrl,
                                  size: 56,
                                  radius: 18,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  member.fullName.split(' ').first,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                Text(
                                  member.neighbourhood,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Recently added skills
              SectionHeader(
                title: 'Recently Added Skills',
                actionLabel: 'See all',
                onAction: () => onNavigateTab(1),
              ),
              const SizedBox(height: 10),
              StreamBuilder<List<SkillEntry>>(
                stream: services.skills.watchRecentSkills(limit: 4),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(color: AppColors.primaryPurple),
                      ),
                    );
                  }
                  if (snap.hasError) {
                    return Text(
                      'Could not load skills right now.',
                      style: Theme.of(context).textTheme.bodySmall,
                    );
                  }
                  final skills = snap.data ?? [];
                  if (skills.isEmpty) {
                    return AppSurfaceCard(
                      child: Text(
                        'No skills have been listed yet. Be the first to add one!',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    );
                  }
                  return ResponsiveCardGrid(
                    children: skills.map((skill) {
                      return AppSurfaceCard(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MemberProfileScreen(
                                memberId: skill.ownerId,
                                currentUser: currentUser,
                              ),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                UserAvatar(
                                  name: skill.ownerName,
                                  photoUrl: skill.ownerPhotoUrl,
                                  size: 36,
                                  radius: 11,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        skill.skillName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context).textTheme.titleSmall,
                                      ),
                                      Text(
                                        '${skill.ownerName} · ${skill.neighbourhood}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            CategoryPill(category: skill.category),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Community updates
              SectionHeader(
                title: 'Community Updates',
                actionLabel: 'Open feed',
                onAction: () => onNavigateTab(3),
              ),
              const SizedBox(height: 10),
              StreamBuilder<List<CommunityPost>>(
                stream: services.community.watchRecentPosts(limit: 3),
                builder: (context, snap) {
                  final posts = snap.data ?? [];
                  if (posts.isEmpty) {
                    return AppSurfaceCard(
                      child: Text(
                        'No community updates yet. Share an announcement in the Community tab!',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    );
                  }
                  return AppSurfaceCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (int i = 0; i < posts.length; i++) ...[
                          ListTile(
                            leading: UserAvatar(
                              name: posts[i].authorName,
                              photoUrl: posts[i].authorPhotoUrl,
                              size: 38,
                              radius: 12,
                            ),
                            title: Text(
                              posts[i].content,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${posts[i].authorName} · ${DateFormat.MMMd().format(posts[i].createdAt)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            onTap: () => onNavigateTab(3),
                          ),
                          if (i < posts.length - 1) const Divider(height: 1),
                        ],
                      ],
                    ),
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
