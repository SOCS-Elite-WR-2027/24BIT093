import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/app_user.dart';
import '../../models/community_post.dart';
import '../../providers/app_services_provider.dart';
import '../../services/firebase_error_mapper.dart';
import '../../theme/app_theme.dart';
import '../../utilities/app_dialogs.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/responsive_container.dart';
import '../../widgets/user_avatar.dart';
import 'post_comments_screen.dart';

/// Community feed backed by Cloud Firestore `community_posts`.
class CommunityScreen extends StatelessWidget {
  final AppUser currentUser;

  const CommunityScreen({super.key, required this.currentUser});

  Future<void> _showCreatePostDialog(BuildContext context) async {
    final contentController = TextEditingController();
    String selectedType = PostTypes.all.first;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('New Community Post'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(labelText: 'Post Type'),
                  items: PostTypes.all
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => selectedType = v ?? selectedType),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: contentController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Message',
                    hintText: 'Share an event, local need, or announcement...',
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Publish')),
          ],
        ),
      ),
    );

    if (confirmed != true || contentController.text.trim().isEmpty) return;

    if (!context.mounted) return;
    try {
      await AppServicesProvider.of(context).community.createPost(
            authorId: currentUser.uid,
            authorName: currentUser.fullName,
            authorPhotoUrl: currentUser.photoUrl,
            neighbourhood: currentUser.neighbourhood,
            postType: selectedType,
            content: contentController.text,
          );
      if (!context.mounted) return;
      AppDialogs.showSnackBar(context, 'Post published to community feed!');
    } catch (e) {
      if (!context.mounted) return;
      AppDialogs.showSnackBar(context, FirebaseErrorMapper.toMessage(e));
    }
  }

  Future<void> _reportPost(BuildContext context, CommunityPost post) async {
    final reasonController = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report Post'),
        content: TextField(
          controller: reasonController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Reason',
            hintText: 'Tell administrators why this post should be reviewed...',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit')),
        ],
      ),
    );
    if (ok != true || reasonController.text.trim().isEmpty) return;
    if (!context.mounted) return;
    try {
      await AppServicesProvider.of(context).community.submitReport(
            reporterId: currentUser.uid,
            reporterName: currentUser.fullName,
            targetType: 'post',
            targetId: post.id,
            targetSummary: post.content.length > 80
                ? '${post.content.substring(0, 80)}...'
                : post.content,
            reason: reasonController.text,
          );
      if (!context.mounted) return;
      AppDialogs.showSnackBar(context, 'Post reported to administrators.');
    } catch (e) {
      if (!context.mounted) return;
      AppDialogs.showSnackBar(context, FirebaseErrorMapper.toMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = AppServicesProvider.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Community')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreatePostDialog(context),
        icon: const Icon(Icons.edit_outlined),
        label: const Text('New Post'),
      ),
      body: StreamBuilder<List<CommunityPost>>(
        stream: services.community.watchPosts(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryPurple),
            );
          }
          if (snap.hasError) {
            return EmptyState(
              icon: Icons.error_outline,
              title: 'Could not load feed',
              message: FirebaseErrorMapper.toMessage(snap.error!),
            );
          }

          final posts = snap.data ?? [];
          if (posts.isEmpty) {
            return EmptyState(
              icon: Icons.forum_outlined,
              title: 'No community posts yet',
              message: 'Start a conversation, share an event, or post a local need.',
              actionLabel: 'Create Post',
              onAction: () => _showCreatePostDialog(context),
            );
          }

          return SingleChildScrollView(
            child: ResponsiveContainer(
              bottomPadding: 96,
              child: Column(
                children: posts.map((post) {
                  final isAuthor = post.authorId == currentUser.uid;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppSurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              UserAvatar(
                                name: post.authorName,
                                photoUrl: post.authorPhotoUrl,
                                size: 40,
                                radius: 12,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      post.authorName,
                                      style: Theme.of(context).textTheme.titleSmall,
                                    ),
                                    Text(
                                      '${post.neighbourhood} · ${DateFormat.MMMd().add_jm().format(post.createdAt)}',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (value) async {
                                  if (value == 'delete') {
                                    final ok = await AppDialogs.confirmAction(
                                      context,
                                      title: 'Delete post?',
                                      message: 'Remove this post permanently?',
                                      confirmLabel: 'Delete',
                                      isDestructive: true,
                                    );
                                    if (ok) {
                                      await services.community.deletePost(post.id);
                                    }
                                  } else if (value == 'report') {
                                    await _reportPost(context, post);
                                  }
                                },
                                itemBuilder: (_) => [
                                  if (isAuthor)
                                    const PopupMenuItem(value: 'delete', child: Text('Delete'))
                                  else
                                    const PopupMenuItem(value: 'report', child: Text('Report post')),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.softPurple,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              post.postType,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryPurple,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(post.content, style: Theme.of(context).textTheme.bodyMedium),
                          const SizedBox(height: 12),
                          TextButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PostCommentsScreen(
                                    post: post,
                                    currentUser: currentUser,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.comment_outlined, size: 17),
                            label: Text('Comments (${post.commentCount})'),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}
