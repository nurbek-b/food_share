import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/firestore_paths.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/batch_entity.dart';
import '../models/batch_model.dart';
import '../models/comment_model.dart';
import '../models/like_model.dart';

abstract class BatchRemoteDataSource {
  Stream<BatchModel> watchBatch(String batchId);
  Future<BatchModel> getBatch(String batchId);
  Future<List<String>> uploadImages({
    required List<File> files,
    required String sellerId,
  });
  Future<List<String>> uploadVideos({
    required List<File> files,
    required String sellerId,
    void Function(double progress)? onProgress,
  });
  Future<String> createBatch(BatchModel batch);
  Future<void> updateBatch(BatchModel batch);
  Future<void> updateBatchStatus({
    required String batchId,
    required BatchStatus status,
  });
  Stream<List<CommentModel>> watchComments(String batchId);
  Future<void> addComment({
    required String batchId,
    required String text,
    required String authorId,
    required String authorName,
    String? authorPhotoUrl,
  });
  Future<void> toggleLike({required String batchId, required String userId});
  Stream<bool> watchIsLikedByUser({
    required String batchId,
    required String userId,
  });
  Future<List<BatchModel>> getBatchesBySeller(String sellerId);
}

class BatchRemoteDataSourceImpl implements BatchRemoteDataSource {
  final FirestoreService firestoreService;
  final StorageService storageService;

  BatchRemoteDataSourceImpl({
    required this.firestoreService,
    required this.storageService,
  });

  CollectionReference<Map<String, dynamic>> get _batches =>
      firestoreService.collection(FirestorePaths.batches);

  @override
  Stream<BatchModel> watchBatch(String batchId) {
    AppLogger.api('Firestore.snapshots', {'path': 'batches/$batchId'});
    return _batches.doc(batchId).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) {
        AppLogger.error('Firestore.snapshots batches/$batchId', 'not found');
        throw const ServerException('Batch not found');
      }
      AppLogger.apiResult('Firestore.snapshots batches/$batchId', snap.data());
      return BatchModel.fromJson(snap.data()!, snap.id);
    });
  }

  @override
  Future<BatchModel> getBatch(String batchId) async {
    AppLogger.api('Firestore.get', {'path': 'batches/$batchId'});
    final snap = await _batches.doc(batchId).get();
    if (!snap.exists || snap.data() == null) {
      AppLogger.error('Firestore.get batches/$batchId', 'not found');
      throw const ServerException('Batch not found');
    }
    AppLogger.apiResult('Firestore.get batches/$batchId', snap.data());
    return BatchModel.fromJson(snap.data()!, snap.id);
  }

  @override
  Future<List<String>> uploadImages({
    required List<File> files,
    required String sellerId,
  }) {
    return storageService.uploadBatchImages(files: files, sellerId: sellerId);
  }

  @override
  Future<List<String>> uploadVideos({
    required List<File> files,
    required String sellerId,
    void Function(double progress)? onProgress,
  }) {
    return storageService.uploadBatchVideos(
      files: files,
      sellerId: sellerId,
      onProgress: onProgress,
    );
  }

  @override
  Future<String> createBatch(BatchModel batch) async {
    AppLogger.api('Firestore.add', {'path': 'batches'});
    final ref = await _batches.add(batch.toCreateJson());
    final place = batch.pickupPlace?.trim();
    if (place != null && place.isNotEmpty) {
      // Seller-only subdocument; the server copies it onto the order after "Иду".
      await ref.collection('private').doc('pickup').set({'place': place});
    }
    AppLogger.apiResult('Firestore.add batches', 'id=${ref.id}');
    return ref.id;
  }

  @override
  Future<void> updateBatch(BatchModel batch) async {
    AppLogger.api('Firestore.update', {'path': 'batches/${batch.id}'});
    await _batches.doc(batch.id).update(batch.toUpdateJson());
    final place = batch.pickupPlace?.trim();
    if (place != null && place.isNotEmpty) {
      // Pickup address was changed: refresh the seller-only subdocument.
      await _batches.doc(batch.id).collection('private').doc('pickup').set({
        'place': place,
      });
    }
    AppLogger.apiResult('Firestore.update batches/${batch.id}', 'ok');
  }

  @override
  Future<void> updateBatchStatus({
    required String batchId,
    required BatchStatus status,
  }) async {
    final update = <String, dynamic>{'status': status.name};
    // Resuming a paused dish must not restart its freshness clock.
    final wasPaused =
        (await _batches.doc(batchId).get()).data()?['status'] == 'paused';
    if (status == BatchStatus.available && !wasPaused) {
      update['cookedAt'] = FieldValue.serverTimestamp();
    }
    AppLogger.api('Firestore.update', {
      'path': 'batches/$batchId',
      'status': status.name,
    });
    await _batches.doc(batchId).update(update);
    AppLogger.apiResult('Firestore.update batches/$batchId', 'ok');
  }

  @override
  Stream<List<CommentModel>> watchComments(String batchId) {
    AppLogger.api('Firestore.snapshots', {'path': 'batches/$batchId/comments'});
    return _batches
        .doc(batchId)
        .collection(FirestorePaths.comments)
        .orderBy('createdAt', descending: true)
        .limit(AppConstants.commentsPageSize)
        .snapshots()
        .map((snap) {
          AppLogger.apiResult(
            'Firestore.snapshots batches/$batchId/comments',
            '${snap.docs.length} doc(s)',
          );
          return snap.docs
              .map((d) => CommentModel.fromJson(d.data(), d.id, batchId))
              .toList();
        });
  }

  @override
  Future<void> addComment({
    required String batchId,
    required String text,
    required String authorId,
    required String authorName,
    String? authorPhotoUrl,
  }) async {
    final comment = CommentModel(
      id: '',
      batchId: batchId,
      authorId: authorId,
      authorName: authorName,
      authorPhotoUrl: authorPhotoUrl,
      text: text,
      createdAt: DateTime.now(),
    );
    final batchRef = _batches.doc(batchId);
    final commentsRef = batchRef.collection(FirestorePaths.comments);

    AppLogger.api('Firestore.transaction', {
      'path': 'batches/$batchId/comments',
    });
    await firestoreService.db.runTransaction((tx) async {
      tx.set(commentsRef.doc(), comment.toJson());
      tx.update(batchRef, {'commentsCount': FieldValue.increment(1)});
    });
    AppLogger.apiResult(
      'Firestore.transaction batches/$batchId/comments',
      'ok',
    );
  }

  @override
  Future<void> toggleLike({
    required String batchId,
    required String userId,
  }) async {
    final batchRef = _batches.doc(batchId);
    final likeRef = batchRef.collection(FirestorePaths.likes).doc(userId);

    AppLogger.api('Firestore.transaction', {
      'path': 'batches/$batchId/likes/$userId',
    });
    String outcome = 'unchanged';
    await firestoreService.db.runTransaction((tx) async {
      final likeSnap = await tx.get(likeRef);
      if (likeSnap.exists) {
        tx.delete(likeRef);
        tx.update(batchRef, {'likesCount': FieldValue.increment(-1)});
        outcome = 'unliked';
      } else {
        tx.set(
          likeRef,
          LikeModel(
            userId: userId,
            batchId: batchId,
            createdAt: DateTime.now(),
          ).toJson(),
        );
        tx.update(batchRef, {'likesCount': FieldValue.increment(1)});
        outcome = 'liked';
      }
    });
    AppLogger.apiResult(
      'Firestore.transaction batches/$batchId/likes/$userId',
      outcome,
    );
  }

  @override
  Stream<bool> watchIsLikedByUser({
    required String batchId,
    required String userId,
  }) {
    AppLogger.api('Firestore.snapshots', {
      'path': 'batches/$batchId/likes/$userId',
    });
    return _batches
        .doc(batchId)
        .collection(FirestorePaths.likes)
        .doc(userId)
        .snapshots()
        .map((snap) {
          AppLogger.apiResult(
            'Firestore.snapshots batches/$batchId/likes/$userId',
            snap.exists,
          );
          return snap.exists;
        });
  }

  @override
  Future<List<BatchModel>> getBatchesBySeller(String sellerId) async {
    AppLogger.api('Firestore.query', {'path': 'batches', 'sellerId': sellerId});
    final snap = await _batches
        .where('sellerId', isEqualTo: sellerId)
        .orderBy('createdAt', descending: true)
        .get();
    AppLogger.apiResult(
      'Firestore.query batches',
      '${snap.docs.length} doc(s)',
    );
    return snap.docs.map((d) => BatchModel.fromJson(d.data(), d.id)).toList();
  }
}
