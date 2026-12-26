import 'package:flutter/material.dart';
import '../models/community_request.dart';
import '../state/skillora_controller.dart';
import '../theme/app_theme.dart';
import '../utilities/app_dialogs.dart';
import '../utilities/responsive.dart';
import '../widgets/empty_state.dart';
import '../widgets/request_card.dart';
import '../widgets/responsive_container.dart';
import 'request_form_screen.dart';

/// Community Requests screen for creating needs and updating their status.
class RequestsScreen extends StatefulWidget {
  final SkilloraController controller;

  const RequestsScreen({super.key, required this.controller});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  RequestStatus? _statusFilter;

  Future<void> _confirmDelete(CommunityRequest req) async {
    final confirmed = await AppDialogs.confirmAction(
      context,
      title: 'Delete request?',
      message: 'Remove "${req.title}" from community requests?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await widget.controller.deleteRequest(req.id);
      if (!mounted) return;
      AppDialogs.showSnackBar(context, 'Request deleted.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final requests = _statusFilter == null
        ? widget.controller.requests
        : widget.controller.requests.where((r) => r.status == _statusFilter).toList();
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Community Requests')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RequestFormScreen(controller: widget.controller),
            ),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Request'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 54,
            child: ListView(
              padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 4),
              scrollDirection: Axis.horizontal,
              children: [
                _FilterChip(
                  label: 'All (${widget.controller.totalRequests})',
                  selected: _statusFilter == null,
                  onTap: () => setState(() => _statusFilter = null),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Open (${widget.controller.openRequestsCount})',
                  selected: _statusFilter == RequestStatus.open,
                  onTap: () => setState(() => _statusFilter = RequestStatus.open),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'In Progress (${widget.controller.inProgressRequestsCount})',
                  selected: _statusFilter == RequestStatus.inProgress,
                  onTap: () => setState(() => _statusFilter = RequestStatus.inProgress),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Completed (${widget.controller.completedRequestsCount})',
                  selected: _statusFilter == RequestStatus.completed,
                  onTap: () => setState(() => _statusFilter = RequestStatus.completed),
                ),
              ],
            ),
          ),
          Expanded(
            child: requests.isEmpty
                ? EmptyState(
                    icon: Icons.assignment_outlined,
                    title: 'No requests here',
                    message: 'Create a community request to ask neighbours for help.',
                    actionLabel: 'New Request',
                    onAction: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RequestFormScreen(controller: widget.controller),
                        ),
                      );
                    },
                  )
                : SingleChildScrollView(
                    child: ResponsiveContainer(
                      topPadding: 10,
                      bottomPadding: 96,
                      child: ResponsiveCardGrid(
                        children: requests.map((req) {
                          return RequestCard(
                            request: req,
                            onStatusChanged: (newStatus) async {
                              await widget.controller.updateRequestStatus(req.id, newStatus);
                              if (!context.mounted) return;
                              AppDialogs.showSnackBar(
                                context,
                                'Status updated to ${newStatus.label}.',
                              );
                            },
                            onEdit: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RequestFormScreen(
                                    controller: widget.controller,
                                    existingRequest: req,
                                  ),
                                ),
                              );
                            },
                            onDelete: () => _confirmDelete(req),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primaryPurple,
      backgroundColor: AppColors.white,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.white : AppColors.textDark,
      ),
      side: BorderSide(color: selected ? AppColors.primaryPurple : AppColors.borderGrey),
    );
  }
}
