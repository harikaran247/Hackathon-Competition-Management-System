import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StorageService {
  static final _storage = FirebaseStorage.instance;

  /// Check if user is authenticated
  static bool get isAuthenticated => FirebaseAuth.instance.currentUser != null;

  /// Get current user ID
  static String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  /// Upload a local [File] (mobile/desktop) or fall back to bytes.
  /// Throws FirebaseException with detailed error message if upload fails.
  static Future<String?> uploadFile({
    required File file,
    required String storagePath,
    void Function(double progress)? onProgress,
  }) async {
    if (!isAuthenticated) {
      throw FirebaseException(
        plugin: 'firebase_storage',
        code: 'unauthenticated',
        message: 'User must be authenticated before uploading files',
      );
    }

    try {
      final bytes = await file.readAsBytes();
      return await uploadBytes(bytes: bytes, storagePath: storagePath, onProgress: onProgress);
    } on FirebaseException {
      rethrow;
    } catch (e) {
      debugPrint('StorageService.uploadFile error: $e');
      throw FirebaseException(
        plugin: 'firebase_storage',
        code: 'unknown',
        message: 'Failed to read file: ${e.toString()}',
      );
    }
  }

  /// Upload raw bytes — works on every platform.
  /// Throws FirebaseException with detailed error message if upload fails.
  static Future<String?> uploadBytes({
    required List<int> bytes,
    required String storagePath,
    void Function(double progress)? onProgress,
  }) async {
    if (!isAuthenticated) {
      throw FirebaseException(
        plugin: 'firebase_storage',
        code: 'unauthenticated',
        message: 'User must be authenticated before uploading files',
      );
    }

    try {
      final ref = _storage.ref().child(storagePath);
      final metadata = SettableMetadata(
        contentType: _contentType(storagePath),
        customMetadata: {'uploadedAt': DateTime.now().toIso8601String()},
      );
      final task = ref.putData(Uint8List.fromList(bytes), metadata);

      // Stream progress for UI and debugging
      task.snapshotEvents.listen((snap) {
        final total = snap.totalBytes == 0 ? null : snap.totalBytes;
        final progress = (total == null)
            ? 0.0
            : (snap.bytesTransferred / (total));
        try {
          if (progress.isFinite) onProgress?.call(progress.clamp(0.0, 1.0));
        } catch (_) {}
        final pct = ((progress * 100)).toStringAsFixed(0);
        debugPrint('Upload progress: $pct%');
      });

      final snapshot = await task.timeout(
        const Duration(seconds: 120),
        onTimeout: () {
          throw FirebaseException(
            plugin: 'firebase_storage',
            code: 'deadline-exceeded',
            message: 'Upload timed out after 120 seconds',
          );
        },
      );
      final url = await snapshot.ref.getDownloadURL();
      debugPrint('StorageService: upload complete → $url');
      // Report full progress on completion
      try { onProgress?.call(1.0); } catch (_) {}
      return url;
    } on FirebaseException catch (e) {
      debugPrint('StorageService FirebaseException: ${e.code} – ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('StorageService unexpected error: $e');
      throw FirebaseException(
        plugin: 'firebase_storage',
        code: 'unknown',
        message: e.toString(),
      );
    }
  }

  static Future<void> deleteFile(String pathOrUrl) async {
    try {
      final ref = pathOrUrl.startsWith('http')
          ? _storage.refFromURL(pathOrUrl)
          : _storage.ref().child(pathOrUrl);
      await ref.delete();
    } on FirebaseException catch (e) {
      debugPrint('StorageService delete error: ${e.code} – ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('StorageService delete unexpected error: $e');
      rethrow;
    }
  }

  static String _contentType(String path) {
    final ext = path.split('.').last.toLowerCase();
    switch (ext) {
      case 'pdf':
        return 'application/pdf';
      case 'ppt':
        return 'application/vnd.ms-powerpoint';
      case 'pptx':
        return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
      case 'zip':
        return 'application/zip';
      default:
        return 'application/octet-stream';
    }
  }
}
