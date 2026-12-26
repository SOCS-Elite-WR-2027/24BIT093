import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/app_user.dart';
import '../../models/community_interactions.dart';
import '../../providers/app_services_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/responsive_container.dart';

/// In-app notifications list backed by Firestore `notifications`.
class NotificationsScreen extends StatelessWidget {
  final AppUser currentUser;

  const NotificationsScreen({super.key, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    final services = AppServicesProvider.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () => services.notifications.markAllAsRead(currentUser.uid),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: StreamBuilder<List<AppNotification>>(
        stream: services.notifications.watchUserNotifications(currentUser.uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryPurple),
            );
          }
          final items = snap.data ?? [];
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All caught up',
              message: 'New connection requests, comments, and updates appear here.',
            );
          }
          return SingleChildScrollView(
            child: ResponsiveContainer(
              bottomPadding: 24,
              child: Column(
                children: items.map((n) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppSurfaceCard(
                      color: n.isRead ? AppColors.white : AppColors.lightLavender,
                      onTap: () {
                        if (!n.isRead) {
                          services.notifications.markAsRead(n.id);
                        }
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            n.isRead
                                ? Icons.notifications_none_rounded
                                : Icons.notifications_active_rounded,
                            color: AppColors.primaryPurple,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  n.title,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: n.isRead ? FontWeight.w600 : FontWeight.w800,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(n.body, style: Theme.of(context).textTheme.bodySmall),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat.MMMd().add_jm().format(n.createdAt),
                                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                ),
                              ],
                            ),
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
