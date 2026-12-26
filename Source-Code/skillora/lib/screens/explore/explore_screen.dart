import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../models/skill_entry.dart';
import '../../providers/app_services_provider.dart';
import '../../services/firebase_error_mapper.dart';
import '../../theme/app_theme.dart';
import '../../utilities/app_dialogs.dart';
import '../../utilities/responsive.dart';
import '../../widgets/app_search_bar.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/category_pill.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/responsive_container.dart';
import '../../widgets/user_avatar.dart';
import '../profile/member_profile_screen.dart';
import '../skills/add_edit_skill_screen.dart';

/// Complete Firestore-backed skill directory with search, 9 categories, and filters.
class ExploreScreen extends StatefulWidget {
  final AppUser currentUser;

  const ExploreScreen({super.key, required this.currentUser});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _availabilityFilter = 'All';
  String _experienceFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _reportSkill(SkillEntry skill) async {
    final reasonController = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report Skill Entry'),
        content: TextField(
          controller: reasonController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Reason',
            hintText: 'Describe why this listing seems inappropriate...',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit')),
        ],
      ),
    );
    if (ok != true || reasonController.text.trim().isEmpty) return;
    if (!mounted) return;

    try {
      await AppServicesProvider.of(context).community.submitReport(
            reporterId: widget.currentUser.uid,
            reporterName: widget.currentUser.fullName,
            targetType: 'skill',
            targetId: skill.id,
            targetSummary: '${skill.skillName} (${skill.ownerName})',
            reason: reasonController.text,
          );
      if (!mounted) return;
      AppDialogs.showSnackBar(context, 'Report submitted for admin review.');
    } catch (e) {
      if (!mounted) return;
      AppDialogs.showSnackBar(context, FirebaseErrorMapper.toMessage(e));
    }
  }

  Future<void> _deleteSkill(SkillEntry skill) async {
    final ok = await AppDialogs.confirmAction(
      context,
      title: 'Delete skill record?',
      message: 'Permanently remove "${skill.skillName}" from the directory?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await AppServicesProvider.of(context).skills.deleteSkill(skill.id);
      if (!mounted) return;
      AppDialogs.showSnackBar(context, 'Skill deleted.');
    } catch (e) {
      if (!mounted) return;
      AppDialogs.showSnackBar(context, FirebaseErrorMapper.toMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = AppServicesProvider.of(context);
    final categories = ['All', ...DirectoryCategories.all];
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Explore Skills')),
      body: Column(
        children: [
          ResponsiveContainer(
            topPadding: 12,
            bottomPadding: 8,
            child: Column(
              children: [
                AppSearchBar(
                  controller: _searchController,
                  hintText: 'Search skill, member, category, or locality...',
                  onChanged: (_) => setState(() {}),
                  onClear: () {
                    _searchController.clear();
                    setState(() {});
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _availabilityFilter,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Availability',
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                        items: ['All', ...DirectoryCategories.availabilityOptions]
                            .map((a) => DropdownMenuItem(value: a, child: Text(a, overflow: TextOverflow.ellipsis)))
                            .toList(),
                        onChanged: (v) => setState(() => _availabilityFilter = v ?? 'All'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _experienceFilter,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Experience',
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                        items: ['All', ...DirectoryCategories.experienceLevels]
                            .map((e) => DropdownMenuItem(value: e, child: Text(e, overflow: TextOverflow.ellipsis)))
                            .toList(),
                        onChanged: (v) => setState(() => _experienceFilter = v ?? 'All'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = categories[index];
                final selected = _selectedCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.primaryPurple,
                  backgroundColor: AppColors.white,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected ? AppColors.white : AppColors.textDark,
                  ),
                  side: BorderSide(
                    color: selected ? AppColors.primaryPurple : AppColors.borderGrey,
                  ),
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<List<SkillEntry>>(
              stream: services.skills.watchAllSkills(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primaryPurple),
                  );
                }
                if (snap.hasError) {
                  return EmptyState(
                    icon: Icons.error_outline,
                    title: 'Could not load directory',
                    message: FirebaseErrorMapper.toMessage(snap.error!),
                  );
                }

                final filtered = (snap.data ?? []).where((s) {
                  if (_selectedCategory != 'All' && s.category != _selectedCategory) return false;
                  if (_availabilityFilter != 'All' && s.availability != _availabilityFilter) {
                    return false;
                  }
                  if (_experienceFilter != 'All' && s.experienceLevel != _experienceFilter) {
                    return false;
                  }
                  return s.matchesSearch(_searchController.text);
                }).toList();

                if (filtered.isEmpty) {
                  return const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching skills found',
                    message: 'Try adjusting your search keywords, category, or filters.',
                  );
                }

                return SingleChildScrollView(
                  child: ResponsiveContainer(
                    topPadding: 6,
                    bottomPadding: 28,
                    child: ResponsiveCardGrid(
                      children: filtered.map((skill) {
                        final isOwner = skill.ownerId == widget.currentUser.uid;
                        return AppSurfaceCard(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MemberProfileScreen(
                                  memberId: skill.ownerId,
                                  currentUser: widget.currentUser,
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
                                    size: 40,
                                    radius: 12,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          skill.ownerName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context).textTheme.titleSmall,
                                        ),
                                        Text(
                                          skill.neighbourhood,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == 'edit') {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => AddEditSkillScreen(
                                              currentUser: widget.currentUser,
                                              existingSkill: skill,
                                            ),
                                          ),
                                        );
                                      } else if (value == 'delete') {
                                        _deleteSkill(skill);
                                      } else if (value == 'report') {
                                        _reportSkill(skill);
                                      }
                                    },
                                    itemBuilder: (_) => [
                                      if (isOwner) ...[
                                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                                        const PopupMenuItem(value: 'delete', child: Text('Delete')),
                                      ] else
                                        const PopupMenuItem(
                                          value: 'report',
                                          child: Text('Report entry'),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                skill.skillName,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                skill.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  CategoryPill(category: skill.category),
                                  _MiniBadge(label: skill.experienceLevel),
                                  _MiniBadge(
                                    label: skill.availability,
                                    color: skill.availability == 'Unavailable'
                                        ? AppColors.textMuted
                                        : AppColors.completedGreen,
                                    bg: skill.availability == 'Unavailable'
                                        ? AppColors.lightGreyBg
                                        : AppColors.completedGreenBg,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color bg;

  const _MiniBadge({
    required this.label,
    this.color = AppColors.textBody,
    this.bg = AppColors.lightGreyBg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}
