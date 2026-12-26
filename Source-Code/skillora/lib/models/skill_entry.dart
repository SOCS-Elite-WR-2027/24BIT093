import 'package:cloud_firestore/cloud_firestore.dart';

/// Official Skillora categories per specification.
class DirectoryCategories {
  static const List<String> all = [
    'Education',
    'Technology',
    'Arts and Crafts',
    'Healthcare',
    'Home Services',
    'Agriculture',
    'Sports',
    'Business',
    'Other',
  ];

  static const List<String> experienceLevels = [
    'Beginner',
    'Intermediate',
    'Experienced',
    'Expert',
  ];

  static const List<String> availabilityOptions = [
    'Available',
    'Weekends Only',
    'Evenings Only',
    'By Appointment',
    'Unavailable',
  ];
}

/// Firestore model for `skills/{skillId}`.
class SkillEntry {
  final String id;
  final String ownerId;
  final String ownerName;
  final String ownerPhotoUrl;
  final String skillName;
  final String category;
  final String description;
  final String experienceLevel;
  final String availability;
  final String neighbourhood;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SkillEntry({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    this.ownerPhotoUrl = '',
    required this.skillName,
    required this.category,
    required this.description,
    required this.experienceLevel,
    required this.availability,
    required this.neighbourhood,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'ownerName': ownerName,
      'ownerPhotoUrl': ownerPhotoUrl,
      'skillName': skillName,
      'category': category,
      'description': description,
      'experienceLevel': experienceLevel,
      'availability': availability,
      'neighbourhood': neighbourhood,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory SkillEntry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return SkillEntry(
      id: doc.id,
      ownerId: d['ownerId'] as String? ?? '',
      ownerName: d['ownerName'] as String? ?? 'Resident',
      ownerPhotoUrl: d['ownerPhotoUrl'] as String? ?? '',
      skillName: d['skillName'] as String? ?? '',
      category: d['category'] as String? ?? 'Other',
      description: d['description'] as String? ?? '',
      experienceLevel: d['experienceLevel'] as String? ?? 'Intermediate',
      availability: d['availability'] as String? ?? 'Available',
      neighbourhood: d['neighbourhood'] as String? ?? '',
      createdAt: _toDate(d['createdAt']),
      updatedAt: _toDate(d['updatedAt']),
    );
  }

  static DateTime _toDate(dynamic v) => v is Timestamp ? v.toDate() : DateTime.now();

  bool matchesSearch(String query) {
    if (query.trim().isEmpty) return true;
    final q = query.trim().toLowerCase();
    return skillName.toLowerCase().contains(q) ||
        ownerName.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q) ||
        neighbourhood.toLowerCase().contains(q) ||
        description.toLowerCase().contains(q);
  }
}
