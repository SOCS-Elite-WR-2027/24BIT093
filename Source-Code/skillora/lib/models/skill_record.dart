/// Available categories for community skills.
class SkillCategories {
  static const List<String> all = [
    'Home Repair',
    'Tutoring',
    'Tech Support',
    'Health & Care',
    'Gardening',
    'Cooking',
    'Crafts',
    'Transport',
    'Other',
  ];
}

/// Represents a single skill record registered by a community member.
class SkillRecord {
  final String id;
  final String memberName;
  final String skillName;
  final String category;
  final String description;
  final String neighbourhood;
  final String availability;
  final String contactInfo;
  final DateTime createdAt;

  const SkillRecord({
    required this.id,
    required this.memberName,
    required this.skillName,
    required this.category,
    required this.description,
    required this.neighbourhood,
    required this.availability,
    this.contactInfo = '',
    required this.createdAt,
  });

  SkillRecord copyWith({
    String? id,
    String? memberName,
    String? skillName,
    String? category,
    String? description,
    String? neighbourhood,
    String? availability,
    String? contactInfo,
    DateTime? createdAt,
  }) {
    return SkillRecord(
      id: id ?? this.id,
      memberName: memberName ?? this.memberName,
      skillName: skillName ?? this.skillName,
      category: category ?? this.category,
      description: description ?? this.description,
      neighbourhood: neighbourhood ?? this.neighbourhood,
      availability: availability ?? this.availability,
      contactInfo: contactInfo ?? this.contactInfo,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'memberName': memberName,
      'skillName': skillName,
      'category': category,
      'description': description,
      'neighbourhood': neighbourhood,
      'availability': availability,
      'contactInfo': contactInfo,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SkillRecord.fromJson(Map<String, dynamic> json) {
    return SkillRecord(
      id: json['id'] as String? ?? '',
      memberName: json['memberName'] as String? ?? '',
      skillName: json['skillName'] as String? ?? '',
      category: json['category'] as String? ?? 'Other',
      description: json['description'] as String? ?? '',
      neighbourhood: json['neighbourhood'] as String? ?? '',
      availability: json['availability'] as String? ?? '',
      contactInfo: json['contactInfo'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
