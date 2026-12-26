import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Signature Skillora white rounded card with subtle border and soft shadow.
class AppSurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final double borderRadius;

  const AppSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.borderRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final decoration = BoxDecoration(
      color: color ?? AppColors.white,
      borderRadius: radius,
      border: Border.all(color: AppColors.borderGrey),
      boxShadow: AppDecorations.softCardShadow,
    );

    return Container(
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(
                padding: padding,
                child: child,
              )
            : InkWell(
                onTap: onTap,
                borderRadius: radius,
                splashColor: AppColors.softPurple,
                highlightColor: AppColors.lightLavender,
                child: Padding(
                  padding: padding,
                  child: child,
                ),
              ),
      ),
    );
  }
}
