import 'package:flutter/material.dart';
import '../models/skill_record.dart';
import '../state/skillora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/skill_card.dart';
import 'skill_detail_screen.dart';
import 'skill_form_screen.dart';

/// Skill Directory screen with search, category chips, and full CRUD actions.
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete skill record?'),
        content: Text('Remove "${skill.skillName}" by ${skill.memberName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.deleteSkill(skill.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Skill record deleted.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filterSkills(widget.controller.skills);
    final categories = ['All', ...SkillCategories.all];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skill Directory'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SkillFormScreen(controller: widget.controller),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Skill'),
      ),
      body: Column(
        children: [
          // Search input
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search skills, people, or neighbourhood...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primaryPurple),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),

          // Category filter bar
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = _selectedCategory == category;
                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Skill list
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching skills',
                    message: 'Try a different keyword or add a new skill record for your neighbourhood.',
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
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final skill = filtered[index];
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
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
