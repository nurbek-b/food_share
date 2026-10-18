import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/batch_entity.dart';
import '../entities/comment_entity.dart';

abstract class BatchRepository {
  /// Real-time stream of a single batch — feeds the batch-detail screen's
  /// live stock/status updates.
  Stream<Either<Failure, BatchEntity>> watchBatch(String batchId);

  Future<Either<Failure, BatchEntity>> getBatch(String batchId);

  Future<Either<Failure, List<String>>> uploadImages({
    required List<File> files,
    required String sellerId,
  });

  /// Uploads any number of optional batch videos (zero is fine — a batch
  /// is valid with only photos). [onProgress] is an aggregate 0.0–1.0
  /// fraction across all files for a progress bar — video files are
  /// typically much larger than a photo, so this is worth surfacing.
  Future<Either<Failure, List<String>>> uploadVideos({
    required List<File> files,
    required String sellerId,
    void Function(double progress)? onProgress,
  });

  Future<Either<Failure, String>> createBatch(BatchEntity batch);

  Future<Either<Failure, void>> updateBatch(BatchEntity batch);

  /// Seller-only: planned -> cooking -> available, stamping `cookedAt`
  /// when transitioning into `available`.
  Future<Either<Failure, void>> updateBatchStatus({
    required String batchId,
    required BatchStatus status,
  });

  Stream<Either<Failure, List<CommentEntity>>> watchComments(String batchId);

  Future<Either<Failure, void>> addComment({
    required String batchId,
    required String text,
    required String authorId,
    required String authorName,
    String? authorPhotoUrl,
  });

  Future<Either<Failure, void>> toggleLike({
    required String batchId,
    required String userId,
  });

  Stream<bool> watchIsLikedByUser({
    required String batchId,
    required String userId,
  });

  Future<Either<Failure, List<BatchEntity>>> getBatchesBySeller(
    String sellerId,
  );
}
