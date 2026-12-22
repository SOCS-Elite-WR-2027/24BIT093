import 'package:flutter/material.dart';
import '../models/skill_record.dart';
import '../state/skillora_controller.dart';
import '../theme/app_theme.dart';
import 'skill_form_screen.dart';

/// Displays complete details for a single skill record.
class SkillDetailScreen extends StatelessWidget {
  final String skillId;
  final SkilloraController controller;

  const SkillDetailScreen({
    super.key,
    required this.skillId,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final match = controller.skills.where((s) => s.id == skillId).toList();
        if (match.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Skill Details')),
            body: const Center(child: Text('This skill record was removed.')),
          );
        }

        final SkillRecord skill = match.first;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Skill Details'),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SkillFormScreen(
                        controller: controller,
                        existingSkill: skill,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline, color: AppColors.dangerRed),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete skill record?'),
                      content: Text('Remove "${skill.skillName}" permanently?'),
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
                  if (ok == true) {
                    await controller.deleteSkill(skill.id);
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.softPurple,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          skill.category,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryPurple,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        skill.skillName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        skill.description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textMuted,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Record Information',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _DetailRow(
                        icon: Icons.person_outline,
                        label: 'Member Name',
                        value: skill.memberName,
                      ),
                      const Divider(height: 22),
                      _DetailRow(
                        icon: Icons.category_outlined,
                        label: 'Category',
                        value: skill.category,
                      ),
                      const Divider(height: 22),
                      _DetailRow(
                        icon: Icons.location_on_outlined,
                        label: 'Neighbourhood',
                        value: skill.neighbourhood,
                      ),
                      const Divider(height: 22),
                      _DetailRow(
                        icon: Icons.schedule_outlined,
                        label: 'Availability',
                        value: skill.availability,
                      ),
                      if (skill.contactInfo.isNotEmpty) ...[
                        const Divider(height: 22),
                        _DetailRow(
                          icon: Icons.call_outlined,
                          label: 'Contact / House',
                          value: skill.contactInfo,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SkillFormScreen(
                        controller: controller,
                        existingSkill: skill,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.edit_rounded),
                label: const Text('Edit Skill Record'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.lightLavender,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 19, color: AppColors.primaryPurple),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
