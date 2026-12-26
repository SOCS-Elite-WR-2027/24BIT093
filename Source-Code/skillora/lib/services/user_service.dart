import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

/// Firestore data service for `users` and private contact subdocuments.
class UserService {
  final FirebaseFirestore _firestore;

  UserService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users => _firestore.collection('users');

  Stream<AppUser?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map(
          (doc) => doc.exists ? AppUser.fromDoc(doc) : null,
        );
  }

  Future<AppUser?> fetchUser(String uid) async {
    final doc = await _users.doc(uid).get();
    return doc.exists ? AppUser.fromDoc(doc) : null;
  }

  Stream<List<AppUser>> watchRecentMembers({int limit = 10}) {
    return _users
        .orderBy('lastActiveAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(AppUser.fromDoc).toList());
  }

  Stream<List<AppUser>> watchAllMembers() {
    return _users
        .orderBy('fullName')
        .snapshots()
        .map((snap) => snap.docs.map(AppUser.fromDoc).toList());
  }

  Future<Map<String, dynamic>> fetchPrivateContact(String uid) async {
    final doc = await _users.doc(uid).collection('private').doc('contact').get();
    return doc.data() ?? {};
  }

  Future<void> updateProfile({
    required String uid,
    required String fullName,
    required String neighbourhood,
    required String bio,
    required bool shareContact,
    required String contactValue,
    String? privatePhone,
  }) async {
    final batch = _firestore.batch();
    batch.update(_users.doc(uid), {
      'fullName': fullName.trim(),
      'neighbourhood': neighbourhood.trim(),
      'bio': bio.trim(),
      'shareContact': shareContact,
      'publicContact': shareContact ? contactValue.trim() : '',
      'lastActiveAt': FieldValue.serverTimestamp(),
    });
    if (privatePhone != null) {
      batch.set(
        _users.doc(uid).collection('private').doc('contact'),
        {
          'phone': privatePhone.trim(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }
    await batch.commit();
  }

  Future<void> updatePhoto({
    required String uid,
    required String photoUrl,
    required String photoPath,
  }) async {
    await _users.doc(uid).update({
      'photoUrl': photoUrl,
      'photoPath': photoPath,
      'lastActiveAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> touchActivity(String uid) async {
    await _users.doc(uid).update({
      'lastActiveAt': FieldValue.serverTimestamp(),
    });
  }
}
