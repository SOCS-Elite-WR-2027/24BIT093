import 'package:cloud_firestore/cloud_firestore.dart';

/// Post categories supported in the Skillora community feed.
class PostTypes {
  static const List<String> all = [
    'Community Activity',
    'Skill-Sharing Event',
    'Local Requirement',
    'Announcement',
    'Help Opportunity',
  ];
}

/// Firestore model for `community_posts/{postId}`.
class CommunityPost {
  final String id;
  final String authorId;
  final String authorName;
  final String authorPhotoUrl;
  final String neighbourhood;
  final String postType;
  final String content;
  final int commentCount;
  final DateTime createdAt;

  const CommunityPost({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorPhotoUrl = '',
    required this.neighbourhood,
    required this.postType,
    required this.content,
    this.commentCount = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorPhotoUrl': authorPhotoUrl,
      'neighbourhood': neighbourhood,
      'postType': postType,
      'content': content,
      'commentCount': commentCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory CommunityPost.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return CommunityPost(
      id: doc.id,
      authorId: d['authorId'] as String? ?? '',
      authorName: d['authorName'] as String? ?? 'Resident',
      authorPhotoUrl: d['authorPhotoUrl'] as String? ?? '',
      neighbourhood: d['neighbourhood'] as String? ?? '',
      postType: d['postType'] as String? ?? PostTypes.all.first,
      content: d['content'] as String? ?? '',
      commentCount: (d['commentCount'] as num?)?.toInt() ?? 0,
      createdAt: d['createdAt'] is Timestamp
          ? (d['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}

/// Firestore model for `comments/{commentId}`.
class PostComment {
  final String id;
  final String postId;
  final String authorId;
  final String authorName;
  final String content;
  final DateTime createdAt;

  const PostComment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'authorId': authorId,
      'authorName': authorName,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory PostComment.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return PostComment(
      id: doc.id,
      postId: d['postId'] as String? ?? '',
      authorId: d['authorId'] as String? ?? '',
      authorName: d['authorName'] as String? ?? 'Resident',
      content: d['content'] as String? ?? '',
      createdAt: d['createdAt'] is Timestamp
          ? (d['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}
