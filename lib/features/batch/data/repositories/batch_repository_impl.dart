import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/error_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/batch_entity.dart';
import '../../domain/entities/comment_entity.dart';
import '../../domain/repositories/batch_repository.dart';
import '../datasources/batch_remote_data_source.dart';
import '../models/batch_model.dart';

class BatchRepositoryImpl implements BatchRepository {
  final BatchRemoteDataSource remoteDataSource;

  BatchRepositoryImpl(this.remoteDataSource);

  @override
  Stream<Either<Failure, BatchEntity>> watchBatch(String batchId) async* {
    try {
      await for (final batch in remoteDataSource.watchBatch(batchId)) {
        yield Right(batch);
      }
    } catch (e) {
      yield Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, BatchEntity>> getBatch(String batchId) async {
    try {
      return Right(await remoteDataSource.getBatch(batchId));
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, List<String>>> uploadImages({
    required List<File> files,
    required String sellerId,
  }) async {
    try {
      final urls = await remoteDataSource.uploadImages(
        files: files,
        sellerId: sellerId,
      );
      return Right(urls);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, List<String>>> uploadVideos({
    required List<File> files,
    required String sellerId,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final urls = await remoteDataSource.uploadVideos(
        files: files,
        sellerId: sellerId,
        onProgress: onProgress,
      );
      return Right(urls);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, String>> createBatch(BatchEntity batch) async {
    try {
      final model = batch is BatchModel ? batch : _toModel(batch);
      final id = await remoteDataSource.createBatch(model);
      return Right(id);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, void>> updateBatch(BatchEntity batch) async {
    try {
      final model = batch is BatchModel ? batch : _toModel(batch);
      await remoteDataSource.updateBatch(model);
      return const Right(null);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, void>> updateBatchStatus({
    required String batchId,
    required BatchStatus status,
  }) async {
    try {
      await remoteDataSource.updateBatchStatus(
        batchId: batchId,
        status: status,
      );
      return const Right(null);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Stream<Either<Failure, List<CommentEntity>>> watchComments(
    String batchId,
  ) async* {
    try {
      await for (final comments in remoteDataSource.watchComments(batchId)) {
        yield Right(comments);
      }
    } catch (e) {
      yield Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, void>> addComment({
    required String batchId,
    required String text,
    required String authorId,
    required String authorName,
    String? authorPhotoUrl,
  }) async {
    try {
      await remoteDataSource.addComment(
        batchId: batchId,
        text: text,
        authorId: authorId,
        authorName: authorName,
        authorPhotoUrl: authorPhotoUrl,
      );
      return const Right(null);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Future<Either<Failure, void>> toggleLike({
    required String batchId,
    required String userId,
  }) async {
    try {
      await remoteDataSource.toggleLike(batchId: batchId, userId: userId);
      return const Right(null);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  @override
  Stream<bool> watchIsLikedByUser({
    required String batchId,
    required String userId,
  }) {
    // A failed like-listener must not crash the screen: treat as "not liked".
    return remoteDataSource
        .watchIsLikedByUser(batchId: batchId, userId: userId)
        .handleError((Object e) => AppLogger.error('watchIsLikedByUser', e));
  }

  @override
  Future<Either<Failure, List<BatchEntity>>> getBatchesBySeller(
    String sellerId,
  ) async {
    try {
      final batches = await remoteDataSource.getBatchesBySeller(sellerId);
      return Right(batches);
    } catch (e) {
      return Left(_mapError(e));
    }
  }

  BatchModel _toModel(BatchEntity e) => BatchModel(
    id: e.id,
    sellerId: e.sellerId,
    sellerName: e.sellerName,
    sellerPhotoUrl: e.sellerPhotoUrl,
    title: e.title,
    description: e.description,
    imageUrls: e.imageUrls,
    videoUrls: e.videoUrls,
    price: e.price,
    totalQuantity: e.totalQuantity,
    remainingQuantity: e.remainingQuantity,
    reservedQuantity: e.reservedQuantity,
    soldQuantity: e.soldQuantity,
    status: e.status,
    category: e.category,
    cookedAt: e.cookedAt,
    availabilityTime: e.availabilityTime,
    pickupEnd: e.pickupEnd,
    pickupPlace: e.pickupPlace,
    deliveryAvailable: e.deliveryAvailable,
    deliveryRadiusKm: e.deliveryRadiusKm,
    deliveryFee: e.deliveryFee,
    ingredients: e.ingredients,
    caloriesPer100g: e.caloriesPer100g,
    portionGrams: e.portionGrams,
    dietaryTags: e.dietaryTags,
    allergens: e.allergens,
    addons: e.addons,
    latitude: e.latitude,
    longitude: e.longitude,
    geohash: e.geohash,
    buildingId: e.buildingId,
    likesCount: e.likesCount,
    commentsCount: e.commentsCount,
    createdAt: e.createdAt,
  );

  Failure _mapError(Object e) {
    return ErrorMapper.toFailure(e);
  }
}
