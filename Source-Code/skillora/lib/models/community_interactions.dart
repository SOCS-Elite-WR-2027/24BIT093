import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore model for `connection_requests/{requestId}`.
class ConnectionRequest {
  final String id;
  final String senderId;
  final String senderName;
  final String receiverId;
  final String receiverName;
  final String status; // 'pending', 'accepted', 'rejected'
  final String message;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ConnectionRequest({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.receiverName,
    required this.status,
    this.message = '',
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'receiverId': receiverId,
      'receiverName': receiverName,
      'status': status,
      'message': message,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory ConnectionRequest.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return ConnectionRequest(
      id: doc.id,
      senderId: d['senderId'] as String? ?? '',
      senderName: d['senderName'] as String? ?? 'Resident',
      receiverId: d['receiverId'] as String? ?? '',
      receiverName: d['receiverName'] as String? ?? 'Resident',
      status: d['status'] as String? ?? 'pending',
      message: d['message'] as String? ?? '',
      createdAt: d['createdAt'] is Timestamp
          ? (d['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: d['updatedAt'] is Timestamp
          ? (d['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}

/// Firestore model for `notifications/{notificationId}`.
class AppNotification {
  final String id;
  final String recipientId;
  final String senderId;
  final String type; // 'connection_request', 'connection_accepted', 'comment', 'community'
  final String title;
  final String body;
  final bool isRead;
  final String targetId;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.recipientId,
    required this.senderId,
    required this.type,
    required this.title,
    required this.body,
    this.isRead = false,
    this.targetId = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'recipientId': recipientId,
      'senderId': senderId,
      'type': type,
      'title': title,
      'body': body,
      'isRead': isRead,
      'targetId': targetId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory AppNotification.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return AppNotification(
      id: doc.id,
      recipientId: d['recipientId'] as String? ?? '',
      senderId: d['senderId'] as String? ?? '',
      type: d['type'] as String? ?? 'community',
      title: d['title'] as String? ?? 'Update',
      body: d['body'] as String? ?? '',
      isRead: d['isRead'] as bool? ?? false,
      targetId: d['targetId'] as String? ?? '',
      createdAt: d['createdAt'] is Timestamp
          ? (d['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}

/// Firestore model for `reports/{reportId}`.
class ContentReport {
  final String id;
  final String reporterId;
  final String reporterName;
  final String targetType; // 'post' or 'skill'
  final String targetId;
  final String targetSummary;
  final String reason;
  final String status; // 'open', 'reviewed', 'removed'
  final DateTime createdAt;

  const ContentReport({
    required this.id,
    required this.reporterId,
    required this.reporterName,
    required this.targetType,
    required this.targetId,
    required this.targetSummary,
    required this.reason,
    this.status = 'open',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'reporterId': reporterId,
      'reporterName': reporterName,
      'targetType': targetType,
      'targetId': targetId,
      'targetSummary': targetSummary,
      'reason': reason,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ContentReport.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return ContentReport(
      id: doc.id,
      reporterId: d['reporterId'] as String? ?? '',
      reporterName: d['reporterName'] as String? ?? 'Resident',
      targetType: d['targetType'] as String? ?? 'post',
      targetId: d['targetId'] as String? ?? '',
      targetSummary: d['targetSummary'] as String? ?? '',
      reason: d['reason'] as String? ?? '',
      status: d['status'] as String? ?? 'open',
      createdAt: d['createdAt'] is Timestamp
          ? (d['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}
