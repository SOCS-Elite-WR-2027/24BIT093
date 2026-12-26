import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../models/community_interactions.dart';
import '../../models/skill_entry.dart';
import '../../providers/app_services_provider.dart';
import '../../services/firebase_error_mapper.dart';
import '../../theme/app_theme.dart';
import '../../utilities/app_dialogs.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/category_pill.dart';
import '../../widgets/responsive_container.dart';
import '../../widgets/section_header.dart';
import '../../widgets/user_avatar.dart';

/// Public member profile screen with privacy-safe contact display & connection requests.
class MemberProfileScreen extends StatefulWidget {
  final String memberId;
  final AppUser currentUser;

  const MemberProfileScreen({
    super.key,
    required this.memberId,
    required this.currentUser,
  });

  @override
  State<MemberProfileScreen> createState() => _MemberProfileScreenState();
}

class _MemberProfileScreenState extends State<MemberProfileScreen> {
  ConnectionRequest? _connection;
  bool _loadingConn = true;
  bool _sending = false;

  bool get _isSelf => widget.memberId == widget.currentUser.uid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadConnection());
  }

  Future<void> _loadConnection() async {
    if (_isSelf) {
      setState(() => _loadingConn = false);
      return;
    }
    try {
      final conn = await AppServicesProvider.of(context)
          .connections
          .getBetween(widget.currentUser.uid, widget.memberId);
      if (mounted) {
        setState(() {
          _connection = conn;
          _loadingConn = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingConn = false);
    }
  }

  Future<void> _connect(AppUser target) async {
    setState(() => _sending = true);
    try {
      await AppServicesProvider.of(context).connections.sendRequest(
            senderId: widget.currentUser.uid,
            senderName: widget.currentUser.fullName,
            receiverId: target.uid,
            receiverName: target.fullName,
          );
      await _loadConnection();
      if (!mounted) return;
      AppDialogs.showSnackBar(context, 'Connection request sent to ${target.fullName}.');
    } catch (e) {
      if (!mounted) return;
      AppDialogs.showSnackBar(context, FirebaseErrorMapper.toMessage(e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = AppServicesProvider.of(context);

    return StreamBuilder<AppUser?>(
      stream: services.users.watchUser(widget.memberId),
      builder: (context, userSnap) {
        if (userSnap.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('Member Profile')),
            body: const Center(
              child: CircularProgressIndicator(color: AppColors.primaryPurple),
            ),
          );
        }

        final member = userSnap.data;
        if (member == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Member Profile')),
            body: const Center(child: Text('Member profile not found.')),
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text(member.fullName)),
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
                        UserAvatar(
                          name: member.fullName,
                          photoUrl: member.photoUrl,
                          size: 76,
                          radius: 24,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          member.fullName,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 15,
                              color: AppColors.primaryPurple,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              member.neighbourhood,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        if (member.bio.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            member.bio,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13),
                          ),
                        ],
                        if (member.shareContact && member.publicContact.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              member.publicContact,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryPurple,
                              ),
                            ),
                          ),
                        ],
                        if (!_isSelf && !_loadingConn) ...[
                          const SizedBox(height: 16),
                          _buildConnectionButton(member),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const SectionHeader(title: 'Registered Skills'),
                  const SizedBox(height: 10),
                  StreamBuilder<List<SkillEntry>>(
                    stream: services.skills.watchUserSkills(member.uid),
                    builder: (context, skillsSnap) {
                      final skills = skillsSnap.data ?? [];
                      if (skillsSnap.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: AppColors.primaryPurple),
                        );
                      }
                      if (skills.isEmpty) {
                        return AppSurfaceCard(
                          child: Text(
                            '${member.fullName} has not listed any skills yet.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        );
                      }
                      return Column(
                        children: skills.map((skill) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: AppSurfaceCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CategoryPill(category: skill.category),
                                  const SizedBox(height: 8),
                                  Text(
                                    skill.skillName,
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    skill.description,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '${skill.experienceLevel} · ${skill.availability}',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primaryPurple,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildConnectionButton(AppUser member) {
    final conn = _connection;
    if (conn != null) {
      if (conn.status == 'accepted') {
        return const Chip(
          avatar: Icon(Icons.check_circle, size: 16, color: AppColors.completedGreen),
          label: Text('Connected'),
        );
      }
      if (conn.status == 'pending') {
        if (conn.receiverId == widget.currentUser.uid) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () async {
                  await AppServicesProvider.of(context)
                      .connections
                      .respond(request: conn, accept: true);
                  await _loadConnection();
                },
                child: const Text('Accept'),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: () async {
                  await AppServicesProvider.of(context)
                      .connections
                      .respond(request: conn, accept: false);
                  await _loadConnection();
                },
                child: const Text('Reject'),
              ),
            ],
          );
        }
        return const Chip(
          avatar: Icon(Icons.hourglass_top, size: 16, color: AppColors.progressAmber),
          label: Text('Request Pending'),
        );
      }
    }

    return ElevatedButton.icon(
      onPressed: _sending ? null : () => _connect(member),
      icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
      label: Text(_sending ? 'Sending...' : 'Connect'),
    );
  }
}
