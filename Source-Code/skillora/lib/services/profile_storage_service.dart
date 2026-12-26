import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

/// Validates and uploads/removes profile pictures in Firebase Storage.
class ProfileStorageService {
  static const int maxFileBytes = 5 * 1024 * 1024; // 5 MB
  static const List<String> allowedExtensions = ['jpg', 'jpeg', 'png', 'webp'];

  final FirebaseStorage _storage;

  ProfileStorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  /// Uploads an image picked via [ImagePicker] and returns its URL & storage path.
  Future<({String url, String path})> uploadProfileImage({
    required String uid,
    required XFile file,
  }) async {
    final ext = _extractExtension(file.name);
    if (!allowedExtensions.contains(ext)) {
      throw Exception('Only JPG, PNG, or WEBP images are allowed.');
    }

    final Uint8List bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      throw Exception('Selected image file is empty.');
    }
    if (bytes.length > maxFileBytes) {
      throw Exception('Image must be smaller than 5 MB.');
    }

    final contentType = ext == 'png'
        ? 'image/png'
        : ext == 'webp'
            ? 'image/webp'
            : 'image/jpeg';

    final path = 'profile_pictures/$uid/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';
    final ref = _storage.ref().child(path);

    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    final url = await ref.getDownloadURL();
    return (url: url, path: path);
  }

  /// Deletes a previously uploaded profile image if it exists.
  Future<void> deleteProfileImage(String storagePath) async {
    if (storagePath.trim().isEmpty) return;
    try {
      await _storage.ref().child(storagePath).delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
  }

  String _extractExtension(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot == -1 || dot == fileName.length - 1) return 'jpg';
    return fileName.substring(dot + 1).toLowerCase();
  }
}
