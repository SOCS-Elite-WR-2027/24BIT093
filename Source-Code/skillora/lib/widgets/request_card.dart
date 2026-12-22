import 'package:flutter/material.dart';
import '../models/community_request.dart';
import '../theme/app_theme.dart';
import 'status_badge.dart';

/// Card displaying a community request with quick status buttons.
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusBadge(status: request.status),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreyBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    request.category,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                const Spacer(),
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
            const SizedBox(height: 8),
            Text(
              request.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              request.description,
              style: const TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.4),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.person_outline, size: 15, color: AppColors.primaryPurple),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${request.requestedBy} · ${request.neighbourhood}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
            if (request.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.lightLavender,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Note: ${request.notes}',
                  style: const TextStyle(fontSize: 12, color: AppColors.deepPurple),
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'Update Status:',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted),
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
                  selectedColor: AppColors.softPurple,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.primaryPurple : AppColors.textMuted,
                  ),
                  side: BorderSide(
                    color: isSelected ? AppColors.primaryPurple : AppColors.borderGrey,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
