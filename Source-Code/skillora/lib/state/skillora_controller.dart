import 'package:flutter/foundation.dart';
import '../data/local_storage_service.dart';
import '../data/seed_data.dart';
import '../models/community_member.dart';
import '../models/community_request.dart';
import '../models/skill_record.dart';

/// Central state controller for Skillora.
/// Keeps UI state in sync with local device storage (SharedPreferences).
class SkilloraController extends ChangeNotifier {
  final LocalStorageService _storage;

  List<SkillRecord> _skills = [];
  List<CommunityRequest> _requests = [];
  bool _isLoading = true;

  SkilloraController({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService();

  List<SkillRecord> get skills => List.unmodifiable(_skills);
  List<CommunityRequest> get requests => List.unmodifiable(_requests);
  bool get isLoading => _isLoading;

  /// Loads records from local storage, or seeds realistic sample data on first run.
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final savedSkills = await _storage.loadSkills();
      final savedRequests = await _storage.loadRequests();

      if (savedSkills != null) {
        _skills = savedSkills;
      } else {
        _skills = SeedData.initialSkills();
        await _storage.saveSkills(_skills);
      }

      if (savedRequests != null) {
        _requests = savedRequests;
      } else {
        _requests = SeedData.initialRequests();
        await _storage.saveRequests(_requests);
      }
    } catch (_) {
      // Fallback safely to in-memory seed records if storage fails.
      _skills = SeedData.initialSkills();
      _requests = SeedData.initialRequests();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Unique community members derived from registered skills.
  List<CommunityMember> get members {
    final grouped = <String, List<SkillRecord>>{};
    for (final skill in _skills) {
      final key = '${skill.memberName.trim().toLowerCase()}|${skill.neighbourhood.trim().toLowerCase()}';
      grouped.putIfAbsent(key, () => []).add(skill);
    }

    final result = grouped.values.map((memberSkills) {
      final first = memberSkills.first;
      return CommunityMember(
        name: first.memberName,
        neighbourhood: first.neighbourhood,
        contactInfo: first.contactInfo,
        skills: memberSkills,
      );
    }).toList();

    result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return result;
  }

  int get totalMembers => members.length;
  int get totalSkills => _skills.length;
  int get totalRequests => _requests.length;

  int get openRequestsCount =>
      _requests.where((r) => r.status == RequestStatus.open).length;
  int get inProgressRequestsCount =>
      _requests.where((r) => r.status == RequestStatus.inProgress).length;
  int get completedRequestsCount =>
      _requests.where((r) => r.status == RequestStatus.completed).length;

  /// Count of skills grouped by category (sorted highest first).
  List<MapEntry<String, int>> get skillsByCategory {
    final map = <String, int>{};
    for (final skill in _skills) {
      map[skill.category] = (map[skill.category] ?? 0) + 1;
    }
    final entries = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  /// Count of skills grouped by neighbourhood (sorted highest first).
  List<MapEntry<String, int>> get skillsByNeighbourhood {
    final map = <String, int>{};
    for (final skill in _skills) {
      map[skill.neighbourhood] = (map[skill.neighbourhood] ?? 0) + 1;
    }
    final entries = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  // ---- Skill CRUD ----

  Future<void> addSkill(SkillRecord record) async {
    _skills = [record, ..._skills];
    notifyListeners();
    await _storage.saveSkills(_skills);
  }

  Future<void> updateSkill(SkillRecord updated) async {
    _skills = _skills.map((s) => s.id == updated.id ? updated : s).toList();
    notifyListeners();
    await _storage.saveSkills(_skills);
  }

  Future<void> deleteSkill(String id) async {
    _skills = _skills.where((s) => s.id != id).toList();
    notifyListeners();
    await _storage.saveSkills(_skills);
  }

  // ---- Request CRUD ----

  Future<void> addRequest(CommunityRequest request) async {
    _requests = [request, ..._requests];
    notifyListeners();
    await _storage.saveRequests(_requests);
  }

  Future<void> updateRequest(CommunityRequest updated) async {
    _requests = _requests.map((r) => r.id == updated.id ? updated : r).toList();
    notifyListeners();
    await _storage.saveRequests(_requests);
  }

  Future<void> updateRequestStatus(String id, RequestStatus newStatus) async {
    _requests = _requests
        .map((r) => r.id == id ? r.copyWith(status: newStatus) : r)
        .toList();
    notifyListeners();
    await _storage.saveRequests(_requests);
  }

  Future<void> deleteRequest(String id) async {
    _requests = _requests.where((r) => r.id != id).toList();
    notifyListeners();
    await _storage.saveRequests(_requests);
  }

  /// Generates a clean plain-text community summary that can be copied/shared.
  String buildSummaryText() {
    final buffer = StringBuffer()
      ..writeln('SKILLORA — COMMUNITY SKILL DIRECTORY SUMMARY')
      ..writeln('--------------------------------------------')
      ..writeln('Community Members : $totalMembers')
      ..writeln('Registered Skills : $totalSkills')
      ..writeln('Total Requests    : $totalRequests')
      ..writeln('  - Open          : $openRequestsCount')
      ..writeln('  - In Progress   : $inProgressRequestsCount')
      ..writeln('  - Completed     : $completedRequestsCount')
      ..writeln()
      ..writeln('SKILLS BY CATEGORY');

    for (final entry in skillsByCategory) {
      buffer.writeln('  • ${entry.key}: ${entry.value}');
    }

    buffer
      ..writeln()
      ..writeln('SKILLS BY NEIGHBOURHOOD');

    for (final entry in skillsByNeighbourhood) {
      buffer.writeln('  • ${entry.key}: ${entry.value}');
    }

    return buffer.toString();
  }

  /// Restores the default sample dataset to local storage.
  Future<void> resetSampleData() async {
    _skills = SeedData.initialSkills();
    _requests = SeedData.initialRequests();
    notifyListeners();
    await _storage.saveSkills(_skills);
    await _storage.saveRequests(_requests);
  }
}
