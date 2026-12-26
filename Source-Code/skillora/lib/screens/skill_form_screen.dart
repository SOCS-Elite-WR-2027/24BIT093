import 'package:flutter/material.dart';
import '../models/skill_record.dart';
import '../state/skillora_controller.dart';
import '../utilities/app_dialogs.dart';
import '../utilities/validators.dart';
import '../widgets/app_surface_card.dart';
import '../widgets/responsive_container.dart';

/// Form screen to add a new skill record or edit an existing one.
class SkillFormScreen extends StatefulWidget {
  final SkilloraController controller;
  final SkillRecord? existingSkill;

  const SkillFormScreen({
    super.key,
    required this.controller,
    this.existingSkill,
  });

  @override
  State<SkillFormScreen> createState() => _SkillFormScreenState();
}

class _SkillFormScreenState extends State<SkillFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _memberNameController;
  late final TextEditingController _skillNameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _neighbourhoodController;
  late final TextEditingController _availabilityController;
  late final TextEditingController _contactController;
  late String _category;

  bool get _isEditing => widget.existingSkill != null;

  @override
  void initState() {
    super.initState();
    final skill = widget.existingSkill;
    _memberNameController = TextEditingController(text: skill?.memberName ?? '');
    _skillNameController = TextEditingController(text: skill?.skillName ?? '');
    _descriptionController = TextEditingController(text: skill?.description ?? '');
    _neighbourhoodController = TextEditingController(text: skill?.neighbourhood ?? '');
    _availabilityController = TextEditingController(text: skill?.availability ?? '');
    _contactController = TextEditingController(text: skill?.contactInfo ?? '');
    _category = skill?.category ?? SkillCategories.all.first;
  }

  @override
  void dispose() {
    _memberNameController.dispose();
    _skillNameController.dispose();
    _descriptionController.dispose();
    _neighbourhoodController.dispose();
    _availabilityController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final record = SkillRecord(
      id: widget.existingSkill?.id ?? 'sk-${DateTime.now().millisecondsSinceEpoch}',
      memberName: _memberNameController.text.trim(),
      skillName: _skillNameController.text.trim(),
      category: _category,
      description: _descriptionController.text.trim(),
      neighbourhood: _neighbourhoodController.text.trim(),
      availability: _availabilityController.text.trim(),
      contactInfo: _contactController.text.trim(),
      createdAt: widget.existingSkill?.createdAt ?? DateTime.now(),
    );

    if (_isEditing) {
      await widget.controller.updateSkill(record);
    } else {
      await widget.controller.addSkill(record);
    }

    if (!mounted) return;
    AppDialogs.showSnackBar(
      context,
      _isEditing ? 'Skill updated!' : 'Skill added to directory!',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Skill' : 'Add Skill'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            bottomPadding: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _memberNameController,
                        decoration: const InputDecoration(
                          labelText: 'Member Name *',
                          hintText: 'e.g., Ananya Rao',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => Validators.minLength(
                          v,
                          minLength: 2,
                          errorMessage: 'Enter member name',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _skillNameController,
                        decoration: const InputDecoration(
                          labelText: 'Skill Name *',
                          hintText: 'e.g., Bicycle Repair',
                          prefixIcon: Icon(Icons.build_outlined),
                        ),
                        validator: (v) => Validators.minLength(
                          v,
                          minLength: 3,
                          errorMessage: 'Enter skill name',
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: SkillCategories.all
                            .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _category = value);
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _neighbourhoodController,
                        decoration: const InputDecoration(
                          labelText: 'Neighbourhood *',
                          hintText: 'e.g., Maple Court',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (v) => Validators.minLength(
                          v,
                          minLength: 2,
                          errorMessage: 'Enter neighbourhood',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _availabilityController,
                        decoration: const InputDecoration(
                          labelText: 'Availability *',
                          hintText: 'e.g., Weekends, 9 AM – 1 PM',
                          prefixIcon: Icon(Icons.schedule_outlined),
                        ),
                        validator: (v) => Validators.minLength(
                          v,
                          minLength: 3,
                          errorMessage: 'Enter availability',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _contactController,
                        decoration: const InputDecoration(
                          labelText: 'House / Phone (optional)',
                          hintText: 'e.g., Apt 204 · +91 98401 11220',
                          prefixIcon: Icon(Icons.call_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description *',
                          hintText: 'Briefly explain how you can help neighbours...',
                          alignLabelWithHint: true,
                        ),
                        validator: (v) => Validators.minLength(
                          v,
                          minLength: 6,
                          errorMessage: 'Add a short description',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save_rounded),
                  label: Text(_isEditing ? 'Save Changes' : 'Save Skill Record'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
