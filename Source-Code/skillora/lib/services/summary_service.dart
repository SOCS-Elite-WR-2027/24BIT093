import '../models/community_request.dart';
import '../models/skill_record.dart';

/// Domain service for aggregating community statistics and formatting summary reports.
class SummaryService {
  /// Groups skills by category sorted from highest count to lowest.
  List<MapEntry<String, int>> countByCategory(List<SkillRecord> skills) {
    final counts = <String, int>{};
    for (final skill in skills) {
      counts[skill.category] = (counts[skill.category] ?? 0) + 1;
    }
    return counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  /// Groups skills by neighbourhood sorted from highest count to lowest.
  List<MapEntry<String, int>> countByNeighbourhood(List<SkillRecord> skills) {
    final counts = <String, int>{};
    for (final skill in skills) {
      counts[skill.neighbourhood] = (counts[skill.neighbourhood] ?? 0) + 1;
    }
    return counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  /// Generates a clean plain-text summary report of current skills and requests.
  String buildTextReport({
    required int totalMembers,
    required List<SkillRecord> skills,
    required List<CommunityRequest> requests,
  }) {
    final openCount = requests.where((r) => r.status == RequestStatus.open).length;
    final inProgressCount =
        requests.where((r) => r.status == RequestStatus.inProgress).length;
    final completedCount =
        requests.where((r) => r.status == RequestStatus.completed).length;

    final buffer = StringBuffer()
      ..writeln('SKILLORA — COMMUNITY SKILL DIRECTORY SUMMARY')
      ..writeln('--------------------------------------------')
      ..writeln('Community Members : $totalMembers')
      ..writeln('Registered Skills : ${skills.length}')
      ..writeln('Total Requests    : ${requests.length}')
      ..writeln('  - Open          : $openCount')
      ..writeln('  - In Progress   : $inProgressCount')
      ..writeln('  - Completed     : $completedCount')
      ..writeln()
      ..writeln('SKILLS BY CATEGORY');

    for (final entry in countByCategory(skills)) {
      buffer.writeln('  • ${entry.key}: ${entry.value}');
    }

    buffer
      ..writeln()
      ..writeln('SKILLS BY NEIGHBOURHOOD');

    for (final entry in countByNeighbourhood(skills)) {
      buffer.writeln('  • ${entry.key}: ${entry.value}');
    }

    return buffer.toString();
  }
}
