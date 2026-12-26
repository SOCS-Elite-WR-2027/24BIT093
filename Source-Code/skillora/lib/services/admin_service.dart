import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/community_interactions.dart';

/// Admin moderation service (all writes are enforced server-side by firestore.rules).
class AdminService {
  final FirebaseFirestore _firestore;

  AdminService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<ContentReport>> watchReports() {
    return _firestore
        .collection('reports')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ContentReport.fromDoc).toList());
  }

  Future<void> dismissReport(String reportId) {
    return _firestore.collection('reports').doc(reportId).update({
      'status': 'reviewed',
    });
  }

  Future<void> removeReportedContent(ContentReport report) async {
    final batch = _firestore.batch();
    final targetCollection = report.targetType == 'skill' ? 'skills' : 'community_posts';
    batch.delete(_firestore.collection(targetCollection).doc(report.targetId));
    batch.update(_firestore.collection('reports').doc(report.id), {
      'status': 'removed',
    });
    await batch.commit();
  }
}
