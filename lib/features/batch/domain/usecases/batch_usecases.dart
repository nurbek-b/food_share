import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/batch_entity.dart';
import '../entities/comment_entity.dart';
import '../repositories/batch_repository.dart';

class WatchBatch {
  final BatchRepository repository;
  WatchBatch(this.repository);
  Stream<Either<Failure, BatchEntity>> call(String batchId) =>
      repository.watchBatch(batchId);
}

class GetBatch {
  final BatchRepository repository;
  GetBatch(this.repository);
  Future<Either<Failure, BatchEntity>> call(String batchId) =>
      repository.getBatch(batchId);
}

class UploadBatchImages {
  final BatchRepository repository;
  UploadBatchImages(this.repository);
  Future<Either<Failure, List<String>>> call({
    required List<File> files,
    required String sellerId,
  }) => repository.uploadImages(files: files, sellerId: sellerId);
}

class UploadBatchVideos {
  final BatchRepository repository;
  UploadBatchVideos(this.repository);
  Future<Either<Failure, List<String>>> call({
    required List<File> files,
    required String sellerId,
    void Function(double progress)? onProgress,
  }) => repository.uploadVideos(
    files: files,
    sellerId: sellerId,
    onProgress: onProgress,
  );
}

class CreateBatch {
  final BatchRepository repository;
  CreateBatch(this.repository);
  Future<Either<Failure, String>> call(BatchEntity batch) =>
      repository.createBatch(batch);
}

class UpdateBatch {
  final BatchRepository repository;
  UpdateBatch(this.repository);
  Future<Either<Failure, void>> call(BatchEntity batch) =>
      repository.updateBatch(batch);
}

class UpdateBatchStatus {
  final BatchRepository repository;
  UpdateBatchStatus(this.repository);
  Future<Either<Failure, void>> call({
    required String batchId,
    required BatchStatus status,
  }) => repository.updateBatchStatus(batchId: batchId, status: status);
}

class WatchComments {
  final BatchRepository repository;
  WatchComments(this.repository);
  Stream<Either<Failure, List<CommentEntity>>> call(String batchId) =>
      repository.watchComments(batchId);
}

class AddComment {
  final BatchRepository repository;
  AddComment(this.repository);
  Future<Either<Failure, void>> call({
    required String batchId,
    required String text,
    required String authorId,
    required String authorName,
    String? authorPhotoUrl,
  }) => repository.addComment(
    batchId: batchId,
    text: text,
    authorId: authorId,
    authorName: authorName,
    authorPhotoUrl: authorPhotoUrl,
  );
}

class ToggleLike {
  final BatchRepository repository;
  ToggleLike(this.repository);
  Future<Either<Failure, void>> call({
    required String batchId,
    required String userId,
  }) => repository.toggleLike(batchId: batchId, userId: userId);
}

class GetBatchesBySeller {
  final BatchRepository repository;
  GetBatchesBySeller(this.repository);
  Future<Either<Failure, List<BatchEntity>>> call(String sellerId) =>
      repository.getBatchesBySeller(sellerId);
}

/// Small seam so [BatchDetailBloc] can depend on "watch whether I've liked
/// this batch" without pulling in the whole [BatchRepository] surface.
abstract class BatchRepositoryLikeWatcher {
  Stream<bool> watch({required String batchId, required String userId});
}
