import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../models/skill_entry.dart';
import '../../providers/app_services_provider.dart';
import '../../services/firebase_error_mapper.dart';
import '../../theme/app_theme.dart';
import '../../utilities/app_dialogs.dart';
import '../../utilities/validators.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/responsive_container.dart';

/// Add or Edit Skill form persisted directly to Cloud Firestore `skills`.
class AddEditSkillScreen extends StatefulWidget {
  final AppUser currentUser;
  final SkillEntry? existingSkill;
  final VoidCallback? onSaved;

  const AddEditSkillScreen({
    super.key,
    required this.currentUser,
    this.existingSkill,
    this.onSaved,
  });

  @override
  State<AddEditSkillScreen> createState() => _AddEditSkillScreenState();
}

class _AddEditSkillScreenState extends State<AddEditSkillScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _neighbourhoodController;
  late String _category;
  late String _experience;
  late String _availability;
  bool _saving = false;

  bool get _isEditing => widget.existingSkill != null;

  @override
  void initState() {
    super.initState();
    final skill = widget.existingSkill;
    _nameController = TextEditingController(text: skill?.skillName ?? '');
    _descriptionController = TextEditingController(text: skill?.description ?? '');
    _neighbourhoodController = TextEditingController(
      text: skill?.neighbourhood ?? widget.currentUser.neighbourhood,
    );
    _category = skill?.category ?? DirectoryCategories.all.first;
    _experience = skill?.experienceLevel ?? DirectoryCategories.experienceLevels[1];
    _availability = skill?.availability ?? DirectoryCategories.availabilityOptions.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _neighbourhoodController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final services = AppServicesProvider.of(context);
      if (_isEditing) {
        await services.skills.updateSkill(
          skillId: widget.existingSkill!.id,
          skillName: _nameController.text,
          category: _category,
          description: _descriptionController.text,
          experienceLevel: _experience,
          availability: _availability,
          neighbourhood: _neighbourhoodController.text,
        );
      } else {
        await services.skills.createSkill(
          ownerId: widget.currentUser.uid,
          ownerName: widget.currentUser.fullName,
          ownerPhotoUrl: widget.currentUser.photoUrl,
          skillName: _nameController.text,
          category: _category,
          description: _descriptionController.text,
          experienceLevel: _experience,
          availability: _availability,
          neighbourhood: _neighbourhoodController.text,
        );
        await services.users.touchActivity(widget.currentUser.uid);
        _nameController.clear();
        _descriptionController.clear();
      }

      if (!mounted) return;
      AppDialogs.showSnackBar(
        context,
        _isEditing ? 'Skill updated successfully!' : 'Skill published to directory!',
      );

      if (_isEditing) {
        Navigator.pop(context);
      } else {
        widget.onSaved?.call();
      }
    } catch (e) {
      if (!mounted) return;
      AppDialogs.showSnackBar(context, FirebaseErrorMapper.toMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Skill' : 'Add Skill')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            bottomPadding: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSurfaceCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Skill Name *',
                          hintText: 'e.g., Electrical Repairs, Python Tutoring',
                          prefixIcon: Icon(Icons.star_outline_rounded),
                        ),
                        validator: (v) => Validators.minLength(
                          v,
                          minLength: 3,
                          errorMessage: 'Enter a valid skill name',
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: DirectoryCategories.all
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setState(() => _category = v ?? _category),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _experience,
                        decoration: const InputDecoration(
                          labelText: 'Experience Level',
                          prefixIcon: Icon(Icons.workspace_premium_outlined),
                        ),
                        items: DirectoryCategories.experienceLevels
                            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (v) => setState(() => _experience = v ?? _experience),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _availability,
                        decoration: const InputDecoration(
                          labelText: 'Availability',
                          prefixIcon: Icon(Icons.schedule_outlined),
                        ),
                        items: DirectoryCategories.availabilityOptions
                            .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                            .toList(),
                        onChanged: (v) => setState(() => _availability = v ?? _availability),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _neighbourhoodController,
                        decoration: const InputDecoration(
                          labelText: 'Neighbourhood *',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (v) => Validators.minLength(
                          v,
                          minLength: 2,
                          errorMessage: 'Enter your neighbourhood',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Description *',
                          hintText: 'Share how you can help residents in your community...',
                          alignLabelWithHint: true,
                        ),
                        validator: (v) => Validators.minLength(
                          v,
                          minLength: 10,
                          errorMessage: 'Add a short description (min 10 characters)',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _saving ? null : _submit,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(_isEditing ? 'Save Changes' : 'Publish Skill'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
