import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/skill_entry.dart';

/// Firestore CRUD and real-time streams for `skills`.
class SkillService {
  final FirebaseFirestore _firestore;

  SkillService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _skills => _firestore.collection('skills');

  Stream<List<SkillEntry>> watchAllSkills() {
    return _skills
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(SkillEntry.fromDoc).toList());
  }

  Stream<List<SkillEntry>> watchRecentSkills({int limit = 6}) {
    return _skills
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(SkillEntry.fromDoc).toList());
  }

  Stream<List<SkillEntry>> watchUserSkills(String ownerId) {
    return _skills
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(SkillEntry.fromDoc).toList());
  }

  Future<void> createSkill({
    required String ownerId,
    required String ownerName,
    required String ownerPhotoUrl,
    required String skillName,
    required String category,
    required String description,
    required String experienceLevel,
    required String availability,
    required String neighbourhood,
  }) async {
    final now = DateTime.now();
    await _skills.add(
      SkillEntry(
        id: '',
        ownerId: ownerId,
        ownerName: ownerName,
        ownerPhotoUrl: ownerPhotoUrl,
        skillName: skillName.trim(),
        category: category,
        description: description.trim(),
        experienceLevel: experienceLevel,
        availability: availability,
        neighbourhood: neighbourhood.trim(),
        createdAt: now,
        updatedAt: now,
      ).toMap(),
    );
  }

  Future<void> updateSkill({
    required String skillId,
    required String skillName,
    required String category,
    required String description,
    required String experienceLevel,
    required String availability,
    required String neighbourhood,
  }) async {
    await _skills.doc(skillId).update({
      'skillName': skillName.trim(),
      'category': category,
      'description': description.trim(),
      'experienceLevel': experienceLevel,
      'availability': availability,
      'neighbourhood': neighbourhood.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteSkill(String skillId) {
    return _skills.doc(skillId).delete();
  }
}
