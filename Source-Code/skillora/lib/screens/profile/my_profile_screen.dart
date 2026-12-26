import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/app_user.dart';
import '../../models/skill_entry.dart';
import '../../providers/app_services_provider.dart';
import '../../services/firebase_error_mapper.dart';
import '../../theme/app_theme.dart';
import '../../utilities/app_dialogs.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/responsive_container.dart';
import '../../widgets/section_header.dart';
import '../../widgets/user_avatar.dart';
import '../admin/admin_dashboard_screen.dart';
import '../notifications/notifications_screen.dart';
import '../skills/add_edit_skill_screen.dart';
import 'connections_screen.dart';
import 'edit_profile_screen.dart';

/// Logged-in user's profile with Firebase Storage photo management, own skills, and logout.
class MyProfileScreen extends StatefulWidget {
  final AppUser currentUser;

  const MyProfileScreen({super.key, required this.currentUser});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  bool _uploadingPhoto = false;

  Future<void> _changePhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1024);
    if (picked == null || !mounted) return;

    setState(() => _uploadingPhoto = true);
    try {
      final services = AppServicesProvider.of(context);
      final uploaded = await services.storage.uploadProfileImage(
        uid: widget.currentUser.uid,
        file: picked,
      );
      if (widget.currentUser.photoPath.isNotEmpty) {
        await services.storage.deleteProfileImage(widget.currentUser.photoPath);
      }
      await services.users.updatePhoto(
        uid: widget.currentUser.uid,
        photoUrl: uploaded.url,
        photoPath: uploaded.path,
      );
      if (!mounted) return;
      AppDialogs.showSnackBar(context, 'Profile picture updated!');
    } catch (e) {
      if (!mounted) return;
      AppDialogs.showSnackBar(context, FirebaseErrorMapper.toMessage(e));
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _removePhoto() async {
    setState(() => _uploadingPhoto = true);
    try {
      final services = AppServicesProvider.of(context);
      await services.storage.deleteProfileImage(widget.currentUser.photoPath);
      await services.users.updatePhoto(
        uid: widget.currentUser.uid,
        photoUrl: '',
        photoPath: '',
      );
      if (!mounted) return;
      AppDialogs.showSnackBar(context, 'Profile picture removed.');
    } catch (e) {
      if (!mounted) return;
      AppDialogs.showSnackBar(context, FirebaseErrorMapper.toMessage(e));
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _logout() async {
    final ok = await AppDialogs.confirmAction(
      context,
      title: 'Logout?',
      message: 'Sign out of your Skillora account on this device?',
      confirmLabel: 'Logout',
    );
    if (!ok || !mounted) return;
    await AppServicesProvider.of(context).auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.currentUser;
    final services = AppServicesProvider.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded, color: AppColors.primaryPurple),
            onPressed: _logout,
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
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        UserAvatar(
                          name: user.fullName,
                          photoUrl: user.photoUrl,
                          size: 84,
                          radius: 26,
                        ),
                        if (_uploadingPhoto)
                          const Positioned.fill(
                            child: Center(
                              child: CircularProgressIndicator(color: AppColors.primaryPurple),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(user.fullName, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      user.neighbourhood.isEmpty ? 'Neighbourhood not set' : user.neighbourhood,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (user.bio.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        user.bio,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _uploadingPhoto ? null : _changePhoto,
                          icon: const Icon(Icons.photo_camera_outlined, size: 17),
                          label: Text(user.photoUrl.isEmpty ? 'Upload Photo' : 'Change Photo'),
                        ),
                        if (user.photoUrl.isNotEmpty)
                          TextButton(
                            onPressed: _uploadingPhoto ? null : _removePhoto,
                            child: const Text(
                              'Remove',
                              style: TextStyle(color: AppColors.dangerRed),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              AppSurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.edit_outlined, color: AppColors.primaryPurple),
                      title: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.w600)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditProfileScreen(currentUser: user),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.people_outline_rounded, color: AppColors.primaryPurple),
                      title: const Text('Connection Requests', style: TextStyle(fontWeight: FontWeight.w600)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ConnectionsScreen(currentUser: user),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.notifications_outlined, color: AppColors.primaryPurple),
                      title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w600)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NotificationsScreen(currentUser: user),
                          ),
                        );
                      },
                    ),
                    if (user.isAdmin) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.admin_panel_settings_outlined, color: AppColors.primaryPurple),
                        title: const Text('Admin Dashboard', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text('Review reports & moderate community content'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AdminDashboardScreen(currentUser: user),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),

              const SectionHeader(title: 'My Listed Skills'),
              const SizedBox(height: 10),
              StreamBuilder<List<SkillEntry>>(
                stream: services.skills.watchUserSkills(user.uid),
                builder: (context, snap) {
                  final skills = snap.data ?? [];
                  if (skills.isEmpty) {
                    return AppSurfaceCard(
                      child: Text(
                        'You have not listed any skills yet. Tap "Add Skill" in the bottom bar!',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    );
                  }
                  return Column(
                    children: skills.map((skill) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppSurfaceCard(
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(skill.skillName, style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text('${skill.category} · ${skill.availability}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddEditSkillScreen(
                                          currentUser: user,
                                          existingSkill: skill,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: AppColors.dangerRed),
                                  onPressed: () async {
                                    final ok = await AppDialogs.confirmAction(
                                      context,
                                      title: 'Delete skill?',
                                      message: 'Remove "${skill.skillName}" permanently?',
                                      confirmLabel: 'Delete',
                                      isDestructive: true,
                                    );
                                    if (!ok) return;
                                    await services.skills.deleteSkill(skill.id);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Logout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
