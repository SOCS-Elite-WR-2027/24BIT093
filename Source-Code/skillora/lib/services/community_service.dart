import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/community_interactions.dart';
import '../models/community_post.dart';

/// Firestore service for `community_posts`, `comments`, and `reports`.
class CommunityService {
  final FirebaseFirestore _firestore;

  CommunityService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _posts =>
      _firestore.collection('community_posts');
  CollectionReference<Map<String, dynamic>> get _comments =>
      _firestore.collection('comments');
  CollectionReference<Map<String, dynamic>> get _reports =>
      _firestore.collection('reports');
  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection('notifications');

  Stream<List<CommunityPost>> watchPosts() {
    return _posts
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(CommunityPost.fromDoc).toList());
  }

  Stream<List<CommunityPost>> watchRecentPosts({int limit = 4}) {
    return _posts
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(CommunityPost.fromDoc).toList());
  }

  Future<void> createPost({
    required String authorId,
    required String authorName,
    required String authorPhotoUrl,
    required String neighbourhood,
    required String postType,
    required String content,
  }) async {
    await _posts.add(
      CommunityPost(
        id: '',
        authorId: authorId,
        authorName: authorName,
        authorPhotoUrl: authorPhotoUrl,
        neighbourhood: neighbourhood,
        postType: postType,
        content: content.trim(),
        createdAt: DateTime.now(),
      ).toMap(),
    );
  }

  Future<void> deletePost(String postId) {
    return _posts.doc(postId).delete();
  }

  Stream<List<PostComment>> watchComments(String postId) {
    return _comments
        .where('postId', isEqualTo: postId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map(PostComment.fromDoc).toList());
  }

  Future<void> addComment({
    required CommunityPost post,
    required String authorId,
    required String authorName,
    required String content,
  }) async {
    final now = DateTime.now();
    final batch = _firestore.batch();
    final commentRef = _comments.doc();

    batch.set(
      commentRef,
      PostComment(
        id: commentRef.id,
        postId: post.id,
        authorId: authorId,
        authorName: authorName,
        content: content.trim(),
        createdAt: now,
      ).toMap(),
    );

    batch.update(_posts.doc(post.id), {
      'commentCount': FieldValue.increment(1),
    });

    if (post.authorId != authorId) {
      batch.set(
        _notifications.doc(),
        AppNotification(
          id: '',
          recipientId: post.authorId,
          senderId: authorId,
          type: 'comment',
          title: 'New comment on your post',
          body: '$authorName commented: ${content.trim()}',
          targetId: post.id,
          createdAt: now,
        ).toMap(),
      );
    }

    await batch.commit();
  }

  Future<void> deleteComment(String commentId, String postId) async {
    final batch = _firestore.batch();
    batch.delete(_comments.doc(commentId));
    batch.update(_posts.doc(postId), {
      'commentCount': FieldValue.increment(-1),
    });
    await batch.commit();
  }

  Future<void> submitReport({
    required String reporterId,
    required String reporterName,
    required String targetType,
    required String targetId,
    required String targetSummary,
    required String reason,
  }) async {
    await _reports.add(
      ContentReport(
        id: '',
        reporterId: reporterId,
        reporterName: reporterName,
        targetType: targetType,
        targetId: targetId,
        targetSummary: targetSummary,
        reason: reason.trim(),
        status: 'open',
        createdAt: DateTime.now(),
      ).toMap(),
    );
  }
}
