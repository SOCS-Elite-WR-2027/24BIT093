import '../data/local_storage_service.dart';
import '../models/community_request.dart';
import '../models/skill_record.dart';

export '../data/local_storage_service.dart';

/// Abstract storage contract so persistence can be swapped or mocked cleanly.
abstract class StorageService {
  Future<List<SkillRecord>?> loadSkills();
  Future<void> saveSkills(List<SkillRecord> skills);
  Future<List<CommunityRequest>?> loadRequests();
  Future<void> saveRequests(List<CommunityRequest> requests);
}

/// Default offline storage service backed by [LocalStorageService] (`shared_preferences`).
class SharedPreferencesStorageService implements StorageService {
  final LocalStorageService _delegate;

  SharedPreferencesStorageService({LocalStorageService? delegate})
      : _delegate = delegate ?? LocalStorageService();

  @override
  Future<List<SkillRecord>?> loadSkills() => _delegate.loadSkills();

  @override
  Future<void> saveSkills(List<SkillRecord> skills) => _delegate.saveSkills(skills);

  @override
  Future<List<CommunityRequest>?> loadRequests() => _delegate.loadRequests();

  @override
  Future<void> saveRequests(List<CommunityRequest> requests) =>
      _delegate.saveRequests(requests);
}

/// In-memory storage implementation useful for isolated unit and widget tests.
class InMemoryStorageService implements StorageService {
  List<SkillRecord>? _skills;
  List<CommunityRequest>? _requests;

  @override
  Future<List<SkillRecord>?> loadSkills() async =>
      _skills == null ? null : List<SkillRecord>.from(_skills!);

  @override
  Future<void> saveSkills(List<SkillRecord> skills) async {
    _skills = List<SkillRecord>.from(skills);
  }

  @override
  Future<List<CommunityRequest>?> loadRequests() async =>
      _requests == null ? null : List<CommunityRequest>.from(_requests!);

  @override
  Future<void> saveRequests(List<CommunityRequest> requests) async {
    _requests = List<CommunityRequest>.from(requests);
  }
}
