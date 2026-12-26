import 'package:flutter/material.dart';
import '../models/skill_record.dart';
import '../state/skillora_controller.dart';
import '../theme/app_theme.dart';
import '../utilities/app_dialogs.dart';
import '../widgets/app_surface_card.dart';
import '../widgets/category_pill.dart';
import '../widgets/responsive_container.dart';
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
                  final ok = await AppDialogs.confirmAction(
                    context,
                    title: 'Delete skill record?',
                    message: 'Remove "${skill.skillName}" permanently?',
                    confirmLabel: 'Delete',
                    isDestructive: true,
                  );
                  if (ok) {
                    await controller.deleteSkill(skill.id);
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  }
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
                  AppSurfaceCard(
                    color: AppColors.lightLavender,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CategoryPill(category: skill.category),
                        const SizedBox(height: 12),
                        Text(
                          skill.skillName,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          skill.description,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppSurfaceCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Record Information',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 16),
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
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('Edit Skill Record'),
                  ),
                ],
              ),
            ),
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
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.softPurple,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 19, color: AppColors.primaryPurple),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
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
