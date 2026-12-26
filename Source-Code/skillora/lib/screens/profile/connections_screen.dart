import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../models/community_interactions.dart';
import '../../providers/app_services_provider.dart';
import '../../services/firebase_error_mapper.dart';
import '../../theme/app_theme.dart';
import '../../utilities/app_dialogs.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/responsive_container.dart';

/// Displays incoming and outgoing connection requests for the authenticated user.
class ConnectionsScreen extends StatelessWidget {
  final AppUser currentUser;

  const ConnectionsScreen({super.key, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    final services = AppServicesProvider.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Connections'),
          bottom: const TabBar(
            labelColor: AppColors.primaryPurple,
            indicatorColor: AppColors.primaryPurple,
            tabs: [
              Tab(text: 'Received'),
              Tab(text: 'Sent'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _RequestsList(
              stream: services.connections.watchIncoming(currentUser.uid),
              isIncoming: true,
            ),
            _RequestsList(
              stream: services.connections.watchOutgoing(currentUser.uid),
              isIncoming: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestsList extends StatelessWidget {
  final Stream<List<ConnectionRequest>> stream;
  final bool isIncoming;

  const _RequestsList({required this.stream, required this.isIncoming});

  @override
  Widget build(BuildContext context) {
    final services = AppServicesProvider.of(context);

    return StreamBuilder<List<ConnectionRequest>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryPurple),
          );
        }
        final items = snap.data ?? [];
        if (items.isEmpty) {
          return EmptyState(
            icon: Icons.people_outline_rounded,
            title: isIncoming ? 'No incoming requests' : 'No sent requests',
            message: 'Connect with skilled residents from any member profile.',
          );
        }
        return SingleChildScrollView(
          child: ResponsiveContainer(
            bottomPadding: 24,
            child: Column(
              children: items.map((req) {
                final title = isIncoming ? req.senderName : req.receiverName;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(title, style: Theme.of(context).textTheme.titleMedium),
                            ),
                            Chip(label: Text(req.status.toUpperCase())),
                          ],
                        ),
                        if (isIncoming && req.status == 'pending') ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              ElevatedButton(
                                onPressed: () async {
                                  try {
                                    await services.connections.respond(
                                      request: req,
                                      accept: true,
                                    );
                                    if (!context.mounted) return;
                                    AppDialogs.showSnackBar(context, 'Connection accepted!');
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    AppDialogs.showSnackBar(
                                      context,
                                      FirebaseErrorMapper.toMessage(e),
                                    );
                                  }
                                },
                                child: const Text('Accept'),
                              ),
                              const SizedBox(width: 10),
                              OutlinedButton(
                                onPressed: () async {
                                  await services.connections.respond(
                                    request: req,
                                    accept: false,
                                  );
                                },
                                child: const Text('Reject'),
                              ),
                            ],
                          ),
                        ] else if (!isIncoming && req.status == 'pending') ...[
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => services.connections.cancelOrRemove(req.id),
                            child: const Text('Cancel Request'),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}
