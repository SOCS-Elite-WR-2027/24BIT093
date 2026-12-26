import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a Skillora community member stored in Firestore `users/{uid}`.
/// Private contact info lives in `users/{uid}/private/contact` unless shared.
class AppUser {
  final String uid;
  final String fullName;
  final String neighbourhood;
  final String bio;
  final String photoUrl;
  final String photoPath;
  final String role; // 'member' or 'admin'
  final String publicContact; // Empty unless user opts in to share
  final bool shareContact;
  final DateTime createdAt;
  final DateTime lastActiveAt;

  const AppUser({
    required this.uid,
    required this.fullName,
    required this.neighbourhood,
    this.bio = '',
    this.photoUrl = '',
    this.photoPath = '',
    this.role = 'member',
    this.publicContact = '',
    this.shareContact = false,
    required this.createdAt,
    required this.lastActiveAt,
  });

  bool get isAdmin => role == 'admin';

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'neighbourhood': neighbourhood,
      'bio': bio,
      'photoUrl': photoUrl,
      'photoPath': photoPath,
      'role': role,
      'publicContact': shareContact ? publicContact : '',
      'shareContact': shareContact,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastActiveAt': Timestamp.fromDate(lastActiveAt),
    };
  }

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppUser(
      uid: doc.id,
      fullName: data['fullName'] as String? ?? 'Resident',
      neighbourhood: data['neighbourhood'] as String? ?? '',
      bio: data['bio'] as String? ?? '',
      photoUrl: data['photoUrl'] as String? ?? '',
      photoPath: data['photoPath'] as String? ?? '',
      role: data['role'] as String? ?? 'member',
      publicContact: data['publicContact'] as String? ?? '',
      shareContact: data['shareContact'] as bool? ?? false,
      createdAt: _toDate(data['createdAt']),
      lastActiveAt: _toDate(data['lastActiveAt']),
    );
  }

  static DateTime _toDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  AppUser copyWith({
    String? fullName,
    String? neighbourhood,
    String? bio,
    String? photoUrl,
    String? photoPath,
    String? publicContact,
    bool? shareContact,
    DateTime? lastActiveAt,
  }) {
    return AppUser(
      uid: uid,
      fullName: fullName ?? this.fullName,
      neighbourhood: neighbourhood ?? this.neighbourhood,
      bio: bio ?? this.bio,
      photoUrl: photoUrl ?? this.photoUrl,
      photoPath: photoPath ?? this.photoPath,
      role: role,
      publicContact: publicContact ?? this.publicContact,
      shareContact: shareContact ?? this.shareContact,
      createdAt: createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }
}
