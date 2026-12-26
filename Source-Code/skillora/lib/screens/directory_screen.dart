import 'package:flutter/material.dart';
import '../models/skill_record.dart';
import '../state/skillora_controller.dart';
import '../theme/app_theme.dart';
import '../utilities/app_dialogs.dart';
import '../utilities/formatters.dart';
import '../utilities/responsive.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_container.dart';
import '../widgets/skill_card.dart';
import 'skill_detail_screen.dart';
import 'skill_form_screen.dart';

/// Responsive Skill Directory with search, category chips, and CRUD actions.
class DirectoryScreen extends StatefulWidget {
  final SkilloraController controller;

  const DirectoryScreen({super.key, required this.controller});

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SkillRecord> _filterSkills(List<SkillRecord> skills) {
    final query = _searchController.text.trim().toLowerCase();
    return skills.where((skill) {
      if (_selectedCategory != 'All' && skill.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return skill.skillName.toLowerCase().contains(query) ||
          skill.memberName.toLowerCase().contains(query) ||
          skill.category.toLowerCase().contains(query) ||
          skill.neighbourhood.toLowerCase().contains(query) ||
          skill.description.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _confirmDelete(SkillRecord skill) async {
    final confirmed = await AppDialogs.confirmAction(
      context,
      title: 'Delete skill record?',
      message: 'Remove "${skill.skillName}" by ${skill.memberName}?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await widget.controller.deleteSkill(skill.id);
      if (!mounted) return;
      AppDialogs.showSnackBar(context, 'Skill record deleted.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filterSkills(widget.controller.skills);
    final categories = ['All', ...SkillCategories.all];
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Skill Directory')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SkillFormScreen(controller: widget.controller),
            ),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Skill'),
      ),
      body: Column(
        children: [
          ResponsiveContainer(
            topPadding: 14,
            bottomPadding: 8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSearchBar(
                  controller: _searchController,
                  hintText: 'Search skills, people, or neighbourhood...',
                  onChanged: (_) => setState(() {}),
                  onClear: () {
                    _searchController.clear();
                    setState(() {});
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  'Showing ${Formatters.pluralize(filtered.length, 'skill')}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),

          // Category filter bar
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = _selectedCategory == category;
                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _selectedCategory = category),
                  selectedColor: AppColors.primaryPurple,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.white : AppColors.textDark,
                  ),
                  backgroundColor: AppColors.white,
                  side: BorderSide(
                    color: isSelected ? AppColors.primaryPurple : AppColors.borderGrey,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),

          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching skills',
                    message:
                        'Try a different keyword or add a new skill record for your neighbourhood.',
                    actionLabel: 'Add Skill',
                    onAction: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SkillFormScreen(controller: widget.controller),
                        ),
                      );
                    },
                  )
                : SingleChildScrollView(
                    child: ResponsiveContainer(
                      topPadding: 8,
                      bottomPadding: 96,
                      child: ResponsiveCardGrid(
                        children: filtered.map((skill) {
                          return SkillCard(
                            skill: skill,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SkillDetailScreen(
                                    skillId: skill.id,
                                    controller: widget.controller,
                                  ),
                                ),
                              );
                            },
                            onEdit: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SkillFormScreen(
                                    controller: widget.controller,
                                    existingSkill: skill,
                                  ),
                                ),
                              );
                            },
                            onDelete: () => _confirmDelete(skill),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
