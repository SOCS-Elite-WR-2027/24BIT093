import 'package:flutter/material.dart';
import '../models/community_request.dart';
import '../state/skillora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/request_card.dart';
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete request?'),
        content: Text('Remove "${req.title}" from community requests?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.deleteRequest(req.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request deleted.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final requests = _statusFilter == null
        ? widget.controller.requests
        : widget.controller.requests.where((r) => r.status == _statusFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Requests'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RequestFormScreen(controller: widget.controller),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New Request'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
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
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 92),
                    itemCount: requests.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final req = requests[index];
                      return RequestCard(
                        request: req,
                        onStatusChanged: (newStatus) async {
                          await widget.controller.updateRequestStatus(req.id, newStatus);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Status updated to ${newStatus.label}.')),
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
                    },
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
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primaryPurple,
      backgroundColor: AppColors.white,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.white : AppColors.textDark,
      ),
      side: BorderSide(color: selected ? AppColors.primaryPurple : AppColors.borderGrey),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    );
  }
}
