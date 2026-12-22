import 'skill_record.dart';

/// Represents a resident grouped with all of their registered skills.
class CommunityMember {
  final String name;
  final String neighbourhood;
  final String contactInfo;
  final List<SkillRecord> skills;

  const CommunityMember({
    required this.name,
    required this.neighbourhood,
    required this.contactInfo,
    required this.skills,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}
