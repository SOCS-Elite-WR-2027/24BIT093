import 'package:flutter/material.dart';
import '../models/community_request.dart';
import '../theme/app_theme.dart';

/// Colored pill badge with subtle dot showing a request's workflow status.
class StatusBadge extends StatelessWidget {
  final RequestStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color textColor;
    Color bgColor;

    switch (status) {
      case RequestStatus.open:
        textColor = AppColors.openBlue;
        bgColor = AppColors.openBlueBg;
        break;
      case RequestStatus.inProgress:
        textColor = AppColors.progressAmber;
        bgColor = AppColors.progressAmberBg;
        break;
      case RequestStatus.completed:
        textColor = AppColors.completedGreen;
        bgColor = AppColors.completedGreenBg;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: textColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
