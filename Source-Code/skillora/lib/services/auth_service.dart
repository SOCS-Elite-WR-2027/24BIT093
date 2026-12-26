import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_user.dart';

/// Handles Firebase email/password authentication and Remember Me preference.
class AuthService {
  static const _rememberKey = 'skillora_remember_email';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<String?> loadRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_rememberKey);
  }

  Future<void> saveRememberedEmail(String email, bool remember) async {
    final prefs = await SharedPreferences.getInstance();
    if (remember) {
      await prefs.setString(_rememberKey, email.trim());
    } else {
      await prefs.remove(_rememberKey);
    }
  }

  /// Registers a new account and creates both public profile and private contact docs.
  Future<UserCredential> register({
    required String fullName,
    required String email,
    required String password,
    required String neighbourhood,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final uid = cred.user!.uid;
    final now = DateTime.now();

    await cred.user!.updateDisplayName(fullName.trim());

    final profile = AppUser(
      uid: uid,
      fullName: fullName.trim(),
      neighbourhood: neighbourhood.trim(),
      role: 'member',
      createdAt: now,
      lastActiveAt: now,
    );

    final batch = _firestore.batch();
    batch.set(_firestore.collection('users').doc(uid), profile.toMap());
    batch.set(
      _firestore.collection('users').doc(uid).collection('private').doc('contact'),
      {
        'email': email.trim(),
        'phone': '',
        'updatedAt': Timestamp.fromDate(now),
      },
    );
    await batch.commit();
    return cred;
  }

  /// Signs in and updates lastActiveAt timestamp.
  Future<UserCredential> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await saveRememberedEmail(email, rememberMe);

    final uid = cred.user?.uid;
    if (uid != null) {
      await _firestore.collection('users').doc(uid).set(
        {'lastActiveAt': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );
    }
    return cred;
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() {
    return _auth.signOut();
  }
}
