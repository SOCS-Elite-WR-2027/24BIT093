import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/community_request.dart';
import '../models/skill_record.dart';

/// Handles saving and loading Skillora records locally on the Android device.
class LocalStorageService {
  static const String _skillsKey = 'skillora_skills_v1';
  static const String _requestsKey = 'skillora_requests_v1';

  Future<List<SkillRecord>?> loadSkills() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_skillsKey);
    if (raw == null || raw.isEmpty) return null;

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => SkillRecord.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveSkills(List<SkillRecord> skills) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(skills.map((s) => s.toJson()).toList());
    await prefs.setString(_skillsKey, encoded);
  }

  Future<List<CommunityRequest>?> loadRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_requestsKey);
    if (raw == null || raw.isEmpty) return null;

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => CommunityRequest.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveRequests(List<CommunityRequest> requests) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(requests.map((r) => r.toJson()).toList());
    await prefs.setString(_requestsKey, encoded);
  }
}
