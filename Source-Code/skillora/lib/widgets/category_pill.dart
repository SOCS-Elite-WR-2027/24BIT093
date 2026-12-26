import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Rounded pill displaying a skill category with a matching simple icon.
class CategoryPill extends StatelessWidget {
  final String category;
  final bool subtle;

  const CategoryPill({
    super.key,
    required this.category,
    this.subtle = false,
  });

  static IconData iconFor(String category) {
    switch (category) {
      case 'Home Repair':
        return Icons.handyman_outlined;
      case 'Tutoring':
        return Icons.school_outlined;
      case 'Tech Support':
        return Icons.devices_outlined;
      case 'Health & Care':
        return Icons.medical_services_outlined;
      case 'Gardening':
        return Icons.yard_outlined;
      case 'Cooking':
        return Icons.restaurant_outlined;
      case 'Crafts':
        return Icons.palette_outlined;
      case 'Transport':
        return Icons.directions_car_outlined;
      default:
        return Icons.star_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = subtle ? AppColors.lightGreyBg : AppColors.softPurple;
    final fgColor = subtle ? AppColors.textBody : AppColors.primaryPurple;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconFor(category), size: 13, color: fgColor),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              category,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: fgColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
