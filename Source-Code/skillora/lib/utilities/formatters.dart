/// Formatting helpers shared across Skillora screens and widgets.
class Formatters {
  /// Returns up to two uppercase initials from a person's full name.
  static String extractInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  /// Formats a count with singular or plural label.
  static String pluralize(int count, String singular, {String? plural}) {
    final word = count == 1 ? singular : (plural ?? '${singular}s');
    return '$count $word';
  }

  /// Formats a [DateTime] as a concise `DD Mon YYYY` string.
  static String formatShortDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }
}
