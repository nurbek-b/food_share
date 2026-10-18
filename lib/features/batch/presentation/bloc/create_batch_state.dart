part of 'create_batch_bloc.dart';

class CreateBatchState extends Equatable {
  final List<File> images;

  /// Optional and multiple — a batch is valid with photos alone, or with
  /// any number of videos. [videoThumbnails] is parallel to [videos] (same
  /// index = same clip); each entry is a locally-generated preview frame,
  /// never uploaded itself.
  final List<File> videos;
  final List<File?> videoThumbnails;
  final double videoUploadProgress;

  final String title;
  final String description;
  final double price;
  final int totalQuantity;
  final String category;
  final DateTime? availabilityTime;
  final bool isSubmitting;
  final String? errorMessage;
  final String? createdBatchId;

  const CreateBatchState({
    this.images = const [],
    this.videos = const [],
    this.videoThumbnails = const [],
    this.videoUploadProgress = 0,
    this.title = '',
    this.description = '',
    this.price = 0,
    this.totalQuantity = 0,
    this.category = 'other',
    this.availabilityTime,
    this.isSubmitting = false,
    this.errorMessage,
    this.createdBatchId,
  });

  bool get isValid =>
      title.trim().isNotEmpty &&
      price > 0 &&
      totalQuantity > 0 &&
      images.isNotEmpty;

  CreateBatchState copyWith({
    List<File>? images,
    List<File>? videos,
    List<File?>? videoThumbnails,
    double? videoUploadProgress,
    String? title,
    String? description,
    double? price,
    int? totalQuantity,
    String? category,
    DateTime? availabilityTime,
    bool? isSubmitting,
    String? errorMessage,
    String? createdBatchId,
    bool clearError = false,
  }) {
    return CreateBatchState(
      images: images ?? this.images,
      videos: videos ?? this.videos,
      videoThumbnails: videoThumbnails ?? this.videoThumbnails,
      videoUploadProgress: videoUploadProgress ?? this.videoUploadProgress,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      category: category ?? this.category,
      availabilityTime: availabilityTime ?? this.availabilityTime,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      createdBatchId: createdBatchId ?? this.createdBatchId,
    );
  }

  @override
  List<Object?> get props => [
    images,
    videos,
    videoThumbnails,
    videoUploadProgress,
    title,
    description,
    price,
    totalQuantity,
    category,
    availabilityTime,
    isSubmitting,
    errorMessage,
    createdBatchId,
  ];
}
