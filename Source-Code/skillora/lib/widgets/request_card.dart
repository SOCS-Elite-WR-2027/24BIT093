import 'package:flutter/material.dart';
import '../models/community_request.dart';
import '../theme/app_theme.dart';
import 'app_surface_card.dart';
import 'category_pill.dart';
import 'status_badge.dart';

/// Card displaying a community request with quick status update pills.
class RequestCard extends StatelessWidget {
  final CommunityRequest request;
  final ValueChanged<RequestStatus> onStatusChanged;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const RequestCard({
    super.key,
    required this.request,
    required this.onStatusChanged,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(status: request.status),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: CategoryPill(category: request.category, subtle: true),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 19, color: AppColors.textMuted),
                tooltip: 'Edit request',
                visualDensity: VisualDensity.compact,
                onPressed: onEdit,
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 19, color: AppColors.dangerRed),
                tooltip: 'Delete request',
                visualDensity: VisualDensity.compact,
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            request.title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 5),
          Text(
            request.description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 15, color: AppColors.primaryPurple),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '${request.requestedBy} · ${request.neighbourhood}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          if (request.notes.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.lightLavender,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.softPurple),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.sticky_note_2_outlined, size: 14, color: AppColors.primaryPurple),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      request.notes,
                      style: const TextStyle(fontSize: 12, color: AppColors.deepPurple, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          const Text(
            'Update Status',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: RequestStatus.values.map((status) {
              final isSelected = request.status == status;
              return ChoiceChip(
                label: Text(status.label),
                selected: isSelected,
                onSelected: (_) => onStatusChanged(status),
                showCheckmark: false,
                selectedColor: AppColors.softPurple,
                backgroundColor: AppColors.white,
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? AppColors.primaryPurple : AppColors.textMuted,
                ),
                side: BorderSide(
                  color: isSelected ? AppColors.primaryPurple : AppColors.borderGrey,
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
