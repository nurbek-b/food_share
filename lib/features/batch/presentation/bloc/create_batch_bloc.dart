import 'dart:io';

import '../../../../core/services/analytics_service.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/error_mapper.dart';
import '../../domain/entities/batch_entity.dart';
import '../../domain/usecases/batch_usecases.dart';

part 'create_batch_event.dart';
part 'create_batch_state.dart';

/// Drives the seller "Create Batch" form. Publishing does two network
/// calls: upload images to Storage, then write the batch doc with
/// `remainingQuantity = totalQuantity` seeded once (see BatchModel.toCreateJson).
class CreateBatchBloc extends Bloc<CreateBatchEvent, CreateBatchState> {
  final UploadBatchImages uploadBatchImages;
  final UploadBatchVideos uploadBatchVideos;
  final CreateBatch createBatch;

  CreateBatchBloc({
    required this.uploadBatchImages,
    required this.uploadBatchVideos,
    required this.createBatch,
  }) : super(const CreateBatchState()) {
    on<CreateBatchImagesPicked>(
      (event, emit) =>
          emit(state.copyWith(images: [...state.images, ...event.files])),
    );
    on<CreateBatchImageRemoved>((event, emit) {
      final updated = [...state.images]..removeAt(event.index);
      emit(state.copyWith(images: updated));
    });
    on<CreateBatchVideoPicked>(
      (event, emit) => emit(
        state.copyWith(
          videos: [...state.videos, event.video],
          videoThumbnails: [...state.videoThumbnails, event.thumbnail],
        ),
      ),
    );
    on<CreateBatchVideoRemoved>((event, emit) {
      final videos = [...state.videos]..removeAt(event.index);
      final thumbnails = [...state.videoThumbnails]..removeAt(event.index);
      emit(state.copyWith(videos: videos, videoThumbnails: thumbnails));
    });
    on<CreateBatchFieldChanged>(
      (event, emit) => emit(
        state.copyWith(
          title: event.title ?? state.title,
          description: event.description ?? state.description,
          price: event.price ?? state.price,
          totalQuantity: event.totalQuantity ?? state.totalQuantity,
          category: event.category ?? state.category,
          availabilityTime: event.availabilityTime ?? state.availabilityTime,
        ),
      ),
    );
    on<CreateBatchSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    CreateBatchSubmitted event,
    Emitter<CreateBatchState> emit,
  ) async {
    if (!state.isValid) {
      emit(
        state.copyWith(
          errorMessage: ErrorMapper.messageFor(ErrorKind.validation),
        ),
      );
      return;
    }

    emit(state.copyWith(isSubmitting: true, clearError: true));

    final uploadResult = await uploadBatchImages(
      files: state.images,
      sellerId: event.sellerId,
    );

    final imageUrls = uploadResult.fold<List<String>?>((failure) {
      emit(state.copyWith(isSubmitting: false, errorMessage: failure.message));
      return null;
    }, (urls) => [...event.existingImageUrls, ...urls]);
    if (imageUrls == null) return;

    List<String> videoUrls = const [];
    if (state.videos.isNotEmpty) {
      final videoResult = await uploadBatchVideos(
        files: state.videos,
        sellerId: event.sellerId,
        onProgress: (progress) =>
            emit(state.copyWith(videoUploadProgress: progress)),
      );
      final resolvedUrls = videoResult.fold<List<String>?>((failure) {
        emit(
          state.copyWith(isSubmitting: false, errorMessage: failure.message),
        );
        return null;
      }, (urls) => urls);
      if (resolvedUrls == null) return; // upload failed, error already emitted
      videoUrls = resolvedUrls;
    }

    final batch = BatchEntity(
      id: '',
      sellerId: event.sellerId,
      sellerName: event.sellerName,
      sellerPhotoUrl: event.sellerPhotoUrl,
      title: state.title,
      description: state.description,
      imageUrls: imageUrls,
      videoUrls: videoUrls,
      price: state.price,
      totalQuantity: state.totalQuantity,
      remainingQuantity: state.totalQuantity,
      reservedQuantity: 0,
      soldQuantity: 0,
      status: BatchStatus.planned,
      category: state.category,
      cookedAt: state.availabilityTime ?? DateTime.now(),
      availabilityTime: state.availabilityTime ?? DateTime.now(),
      pickupEnd: (state.availabilityTime ?? DateTime.now()).add(
        const Duration(hours: 2),
      ),
      pickupPlace: event.pickupPlace,
      deliveryAvailable: event.deliveryAvailable,
      deliveryRadiusKm: event.deliveryAvailable ? event.deliveryRadiusKm : null,
      deliveryFee: event.deliveryAvailable ? event.deliveryFee : 0,
      ingredients: event.ingredients,
      caloriesPer100g: event.caloriesPer100g,
      portionGrams: event.portionGrams,
      dietaryTags: event.dietaryTags,
      allergens: event.allergens,
      addons: event.addons,
      latitude: event.latitude,
      longitude: event.longitude,
      geohash: event.geohash,
      buildingId: event.buildingId,
      createdAt: DateTime.now(),
    );

    final result = await createBatch(batch);
    result.fold(
      (f) => Analytics.event(AnalyticsEvents.batchPublishFailed, {
        'kind': f.kind.name,
      }),
      (id) => Analytics.event(AnalyticsEvents.batchPublished, {'batch_id': id}),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(isSubmitting: false, errorMessage: failure.message),
      ),
      (id) => emit(state.copyWith(isSubmitting: false, createdBatchId: id)),
    );
  }
}
