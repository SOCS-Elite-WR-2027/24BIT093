import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../providers/app_services_provider.dart';
import '../../services/firebase_error_mapper.dart';
import '../../utilities/app_dialogs.dart';
import '../../utilities/validators.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/responsive_container.dart';

/// Allows authenticated users to edit ONLY their own profile and contact privacy.
class EditProfileScreen extends StatefulWidget {
  final AppUser currentUser;

  const EditProfileScreen({super.key, required this.currentUser});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _neighbourhoodController;
  late final TextEditingController _bioController;
  late final TextEditingController _contactController;
  late bool _shareContact;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentUser.fullName);
    _neighbourhoodController = TextEditingController(text: widget.currentUser.neighbourhood);
    _bioController = TextEditingController(text: widget.currentUser.bio);
    _contactController = TextEditingController(text: widget.currentUser.publicContact);
    _shareContact = widget.currentUser.shareContact;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _neighbourhoodController.dispose();
    _bioController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await AppServicesProvider.of(context).users.updateProfile(
            uid: widget.currentUser.uid,
            fullName: _nameController.text,
            neighbourhood: _neighbourhoodController.text,
            bio: _bioController.text,
            shareContact: _shareContact,
            contactValue: _contactController.text,
            privatePhone: _contactController.text,
          );
      if (!mounted) return;
      AppDialogs.showSnackBar(context, 'Profile updated.');
      Navigator.pop(context);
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
      appBar: AppBar(title: const Text('Edit Profile')),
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
                          labelText: 'Full Name *',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => Validators.minLength(
                          v,
                          minLength: 2,
                          errorMessage: 'Enter your name',
                        ),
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
                        controller: _bioController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Short Biography',
                          hintText: 'Tell neighbours about your background or interests...',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _contactController,
                        decoration: const InputDecoration(
                          labelText: 'Contact Info (private by default)',
                          hintText: 'Phone number or preferred contact',
                          prefixIcon: Icon(Icons.call_outlined),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Share contact publicly',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text(
                          'When off, your contact remains private.',
                          style: TextStyle(fontSize: 12),
                        ),
                        value: _shareContact,
                        onChanged: (v) => setState(() => _shareContact = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.save_rounded),
                  label: Text(_saving ? 'Saving...' : 'Save Profile'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
