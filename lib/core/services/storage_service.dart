import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

import '../utils/app_logger.dart';

/// Handles all Firebase Storage uploads/deletes: batch photos, batch
/// videos, and seller kitchen-gallery photos.
class StorageService {
  final FirebaseStorage _storage;
  static const _uuid = Uuid();

  StorageService({FirebaseStorage? storage})
    : _storage = storage ?? FirebaseStorage.instance;

  /// Uploads a single image under `batch_images/{sellerId}/{uuid}.jpg` and
  /// returns its public download URL.
  Future<String> uploadBatchImage({
    required File file,
    required String sellerId,
  }) async {
    try {
      final fileName = '${_uuid.v4()}.jpg';
      final path = 'batch_images/$sellerId/$fileName';
      AppLogger.api('Storage.putFile', {'path': path});
      final ref = _storage.ref(path);
      final task = await ref.putFile(
        file,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final url = await task.ref.getDownloadURL();
      AppLogger.apiResult('Storage.putFile', url);
      return url;
    } catch (e) {
      AppLogger.error('Storage.putFile', e);
      rethrow; // ErrorMapper turns this into a friendly message
    }
  }

  Future<List<String>> uploadBatchImages({
    required List<File> files,
    required String sellerId,
  }) async {
    final urls = await Future.wait(
      files.map((f) => uploadBatchImage(file: f, sellerId: sellerId)),
    );
    return urls;
  }

  Future<void> deleteImage(String downloadUrl) async {
    AppLogger.api('Storage.delete', {'url': downloadUrl});
    try {
      await _storage.refFromURL(downloadUrl).delete();
      AppLogger.apiResult('Storage.delete', 'ok');
    } catch (e) {
      // Non-fatal: image may already be gone.
      AppLogger.apiResult('Storage.delete', 'skipped ($e)');
    }
  }

  /// Uploads a single short video under `batch_videos/{sellerId}/{uuid}.mp4`
  /// and returns its public download URL. Videos are optional on a batch —
  /// callers decide whether to attach any at all.
  ///
  /// [onProgress] receives a 0.0–1.0 fraction as the upload streams, so the
  /// create-batch UI can show a real progress bar for what's typically a
  /// much larger payload than a photo.
  Future<String> uploadBatchVideo({
    required File file,
    required String sellerId,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final fileName = '${_uuid.v4()}.mp4';
      final path = 'batch_videos/$sellerId/$fileName';
      AppLogger.api('Storage.putFile', {'path': path});
      final ref = _storage.ref(path);
      final task = ref.putFile(
        file,
        SettableMetadata(contentType: 'video/mp4'),
      );

      if (onProgress != null) {
        task.snapshotEvents.listen((snapshot) {
          if (snapshot.totalBytes > 0) {
            onProgress(snapshot.bytesTransferred / snapshot.totalBytes);
          }
        });
      }

      final completed = await task;
      final url = await completed.ref.getDownloadURL();
      AppLogger.apiResult('Storage.putFile', url);
      return url;
    } catch (e) {
      AppLogger.error('Storage.putFile', e);
      rethrow; // ErrorMapper turns this into a friendly message
    }
  }

  /// Uploads several videos, reporting a single aggregate 0.0–1.0 progress
  /// across all of them (simple average of each file's own fraction) —
  /// enough for a seller-facing progress bar without per-file UI.
  Future<List<String>> uploadBatchVideos({
    required List<File> files,
    required String sellerId,
    void Function(double overallProgress)? onProgress,
  }) async {
    if (files.isEmpty) return [];
    final perFileProgress = List<double>.filled(files.length, 0);

    void reportAggregate(int index, double value) {
      perFileProgress[index] = value;
      if (onProgress != null) {
        final average = perFileProgress.reduce((a, b) => a + b) / files.length;
        onProgress(average);
      }
    }

    final urls = await Future.wait(
      files.asMap().entries.map(
        (entry) => uploadBatchVideo(
          file: entry.value,
          sellerId: sellerId,
          onProgress: (p) => reportAggregate(entry.key, p),
        ),
      ),
    );
    return urls;
  }

  Future<void> deleteVideo(String downloadUrl) async {
    AppLogger.api('Storage.delete', {'url': downloadUrl});
    try {
      await _storage.refFromURL(downloadUrl).delete();
      AppLogger.apiResult('Storage.delete', 'ok');
    } catch (e) {
      // Non-fatal: video may already be gone.
      AppLogger.apiResult('Storage.delete', 'skipped ($e)');
    }
  }

  /// Uploads a single kitchen/workspace photo under
  /// `kitchen_photos/{userId}/{uuid}.jpg` for a seller's public profile
  /// gallery, and returns its public download URL.
  Future<String> uploadKitchenPhoto({
    required File file,
    required String userId,
  }) async {
    try {
      final fileName = '${_uuid.v4()}.jpg';
      final path = 'kitchen_photos/$userId/$fileName';
      AppLogger.api('Storage.putFile', {'path': path});
      final ref = _storage.ref(path);
      final task = await ref.putFile(
        file,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final url = await task.ref.getDownloadURL();
      AppLogger.apiResult('Storage.putFile', url);
      return url;
    } catch (e) {
      AppLogger.error('Storage.putFile', e);
      rethrow; // ErrorMapper turns this into a friendly message
    }
  }

  /// Uploads an avatar or cover image under
  /// `profile_images/{userId}/{uuid}.jpg` and returns its download URL.
  Future<String> uploadProfileImage({
    required File file,
    required String userId,
    String folder = 'profile_images',
  }) async {
    try {
      final path = '$folder/$userId/${_uuid.v4()}.jpg';
      AppLogger.api('Storage.putFile', {'path': path});
      final task = await _storage
          .ref(path)
          .putFile(file, SettableMetadata(contentType: 'image/jpeg'));
      final url = await task.ref.getDownloadURL();
      AppLogger.apiResult('Storage.putFile', url);
      return url;
    } catch (e) {
      AppLogger.error('Storage.putFile', e);
      rethrow;
    }
  }

  /// Uploads a chat photo (e.g. a payment receipt) under
  /// `chat_images/{orderId}/{userId}/{uuid}.jpg`; only the order's two
  /// participants can read or write it (see storage.rules).
  Future<String> uploadChatImage({
    required File file,
    required String orderId,
    required String userId,
  }) async {
    try {
      final path = 'chat_images/$orderId/$userId/${_uuid.v4()}.jpg';
      AppLogger.api('Storage.putFile', {'path': path});
      final task = await _storage
          .ref(path)
          .putFile(file, SettableMetadata(contentType: 'image/jpeg'))
          .timeout(const Duration(seconds: 40));
      final url = await task.ref.getDownloadURL();
      AppLogger.apiResult('Storage.putFile', url);
      return url;
    } catch (e) {
      AppLogger.error('Storage.putFile', e);
      rethrow;
    }
  }

  Future<List<String>> uploadKitchenPhotos({
    required List<File> files,
    required String userId,
  }) async {
    final urls = await Future.wait(
      files.map((f) => uploadKitchenPhoto(file: f, userId: userId)),
    );
    return urls;
  }

  Future<void> deleteKitchenPhoto(String downloadUrl) async {
    AppLogger.api('Storage.delete', {'url': downloadUrl});
    try {
      await _storage.refFromURL(downloadUrl).delete();
      AppLogger.apiResult('Storage.delete', 'ok');
    } catch (e) {
      // Non-fatal: photo may already be gone.
      AppLogger.apiResult('Storage.delete', 'skipped ($e)');
    }
  }
}
