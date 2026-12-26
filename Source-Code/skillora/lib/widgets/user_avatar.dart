import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utilities/formatters.dart';

/// Displays a user's Firebase Storage profile photo with initials fallback.
class UserAvatar extends StatelessWidget {
  final String name;
  final String photoUrl;
  final double size;
  final double radius;

  const UserAvatar({
    super.key,
    required this.name,
    this.photoUrl = '',
    this.size = 44,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppDecorations.heroGradient,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Text(
        Formatters.extractInitials(name),
        style: TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.34,
        ),
      ),
    );

    if (photoUrl.trim().isEmpty) return fallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        photoUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            width: size,
            height: size,
            color: AppColors.softPurple,
            alignment: Alignment.center,
            child: SizedBox(
              width: size * 0.38,
              height: size * 0.38,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primaryPurple,
              ),
            ),
          );
        },
      ),
    );
  }
}
