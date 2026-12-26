import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/community_interactions.dart';

/// Firestore service for `connection_requests` and related notifications.
class ConnectionService {
  final FirebaseFirestore _firestore;

  ConnectionService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection('connection_requests');
  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection('notifications');

  /// Deterministic pair key prevents duplicate requests in either direction.
  String _pairId(String uidA, String uidB) {
    final list = [uidA, uidB]..sort();
    return '${list[0]}_${list[1]}';
  }

  Stream<List<ConnectionRequest>> watchIncoming(String uid) {
    return _requests
        .where('receiverId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ConnectionRequest.fromDoc).toList());
  }

  Stream<List<ConnectionRequest>> watchOutgoing(String uid) {
    return _requests
        .where('senderId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ConnectionRequest.fromDoc).toList());
  }

  Future<ConnectionRequest?> getBetween(String uidA, String uidB) async {
    final doc = await _requests.doc(_pairId(uidA, uidB)).get();
    return doc.exists ? ConnectionRequest.fromDoc(doc) : null;
  }

  Future<void> sendRequest({
    required String senderId,
    required String senderName,
    required String receiverId,
    required String receiverName,
    String message = '',
  }) async {
    if (senderId == receiverId) {
      throw Exception('You cannot send a connection request to yourself.');
    }

    final docId = _pairId(senderId, receiverId);
    final existing = await _requests.doc(docId).get();
    if (existing.exists) {
      final status = existing.data()?['status'] as String? ?? 'pending';
      if (status == 'pending') {
        throw Exception('A connection request is already pending between you.');
      }
      if (status == 'accepted') {
        throw Exception('You are already connected with this member.');
      }
    }

    final now = DateTime.now();
    final batch = _firestore.batch();
    batch.set(
      _requests.doc(docId),
      ConnectionRequest(
        id: docId,
        senderId: senderId,
        senderName: senderName,
        receiverId: receiverId,
        receiverName: receiverName,
        status: 'pending',
        message: message.trim(),
        createdAt: now,
        updatedAt: now,
      ).toMap(),
    );
    batch.set(
      _notifications.doc(),
      AppNotification(
        id: '',
        recipientId: receiverId,
        senderId: senderId,
        type: 'connection_request',
        title: 'New connection request',
        body: '$senderName wants to connect with you.',
        targetId: docId,
        createdAt: now,
      ).toMap(),
    );
    await batch.commit();
  }

  Future<void> respond({
    required ConnectionRequest request,
    required bool accept,
  }) async {
    final now = DateTime.now();
    final batch = _firestore.batch();
    batch.update(_requests.doc(request.id), {
      'status': accept ? 'accepted' : 'rejected',
      'updatedAt': Timestamp.fromDate(now),
    });

    if (accept) {
      batch.set(
        _notifications.doc(),
        AppNotification(
          id: '',
          recipientId: request.senderId,
          senderId: request.receiverId,
          type: 'connection_accepted',
          title: 'Connection accepted',
          body: '${request.receiverName} accepted your connection request.',
          targetId: request.id,
          createdAt: now,
        ).toMap(),
      );
    }
    await batch.commit();
  }

  Future<void> cancelOrRemove(String requestId) {
    return _requests.doc(requestId).delete();
  }
}
