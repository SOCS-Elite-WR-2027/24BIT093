import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Converts Firebase and network exceptions into friendly, user-facing messages.
class FirebaseErrorMapper {
  static String toMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'user-disabled':
          return 'This account has been disabled. Contact a community admin.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password. Please try again.';
        case 'email-already-in-use':
          return 'An account already exists with this email address.';
        case 'weak-password':
          return 'Password is too weak. Use at least 6 characters.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait a moment and try again.';
        case 'network-request-failed':
          return 'No internet connection. Please check your network and retry.';
        default:
          return error.message ?? 'Authentication failed. Please try again.';
      }
    }

    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'You do not have permission to perform this action.';
        case 'unavailable':
          return 'Service temporarily unavailable. Check your internet connection.';
        case 'not-found':
          return 'The requested record could not be found.';
        case 'canceled':
          return 'The operation was canceled.';
        case 'object-not-found':
          return 'Image file not found in storage.';
        case 'unauthorized':
          return 'You are not authorized to upload or modify this file.';
        default:
          return error.message ?? 'Database error occurred. Please try again.';
      }
    }

    final text = error.toString().replaceFirst('Exception: ', '');
    return text.isEmpty ? 'Something went wrong. Please try again.' : text;
  }
}
