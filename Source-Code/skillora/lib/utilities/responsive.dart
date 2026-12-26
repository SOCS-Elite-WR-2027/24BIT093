import 'package:flutter/widgets.dart';

/// Responsive breakpoint and sizing helpers for Android phones and tablets.
class Responsive {
  static const double compactWidth = 380;
  static const double tabletWidth = 600;
  static const double wideWidth = 840;
  static const double maxContentWidth = 920;

  static double screenWidth(BuildContext context) => MediaQuery.sizeOf(context).width;

  static bool isCompact(BuildContext context) => screenWidth(context) < compactWidth;

  static bool isTablet(BuildContext context) => screenWidth(context) >= tabletWidth;

  static bool isWide(BuildContext context) => screenWidth(context) >= wideWidth;

  /// Horizontal page padding scaled smoothly for small phones through tablets.
  static double horizontalPadding(BuildContext context) {
    final width = screenWidth(context);
    if (width >= wideWidth) return 28;
    if (width >= tabletWidth) return 24;
    if (width < compactWidth) return 14;
    return 18;
  }

  /// Number of dashboard KPI columns for the active screen width.
  static int statColumns(BuildContext context) {
    return screenWidth(context) >= tabletWidth ? 4 : 2;
  }

  /// Number of card list columns (1 on phones, 2 on tablets/landscape).
  static int cardColumns(BuildContext context) {
    return screenWidth(context) >= tabletWidth ? 2 : 1;
  }
}
