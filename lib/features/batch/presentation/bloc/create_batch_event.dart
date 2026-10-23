part of 'create_batch_bloc.dart';

sealed class CreateBatchEvent extends Equatable {
  const CreateBatchEvent();
  @override
  List<Object?> get props => [];
}

class CreateBatchImagesPicked extends CreateBatchEvent {
  final List<File> files;
  const CreateBatchImagesPicked(this.files);
  @override
  List<Object?> get props => [files];
}

class CreateBatchImageRemoved extends CreateBatchEvent {
  final int index;
  const CreateBatchImageRemoved(this.index);
  @override
  List<Object?> get props => [index];
}

/// Fired once a video is picked and its local preview thumbnail has been
/// generated. Video is always optional and a batch may have several —
/// a batch is perfectly valid with only photos, or with zero videos.
class CreateBatchVideoPicked extends CreateBatchEvent {
  final File video;
  final File? thumbnail;
  const CreateBatchVideoPicked({required this.video, this.thumbnail});
  @override
  List<Object?> get props => [video, thumbnail];
}

class CreateBatchVideoRemoved extends CreateBatchEvent {
  final int index;
  const CreateBatchVideoRemoved(this.index);
  @override
  List<Object?> get props => [index];
}

/// Any field left null keeps its current value in state — callers pass only
/// the field(s) that changed (e.g. from a single TextField's onChanged).
class CreateBatchFieldChanged extends CreateBatchEvent {
  final String? title;
  final String? description;
  final double? price;
  final int? totalQuantity;
  final String? category;
  final DateTime? availabilityTime;

  const CreateBatchFieldChanged({
    this.title,
    this.description,
    this.price,
    this.totalQuantity,
    this.category,
    this.availabilityTime,
  });

  @override
  List<Object?> get props => [
    title,
    description,
    price,
    totalQuantity,
    category,
    availabilityTime,
  ];
}

class CreateBatchSubmitted extends CreateBatchEvent {
  final String sellerId;
  final String sellerName;
  final String? sellerPhotoUrl;
  final double latitude;
  final double longitude;
  final String geohash;
  final String? buildingId;
  final String? pickupPlace;
  final bool deliveryAvailable;
  final double? deliveryRadiusKm;
  final int deliveryFee;
  final String ingredients;
  final int? caloriesPer100g;
  final int? portionGrams;
  final List<String> dietaryTags;
  final List<String> allergens;
  final List<BatchAddon> addons;
  final List<String> existingImageUrls;

  const CreateBatchSubmitted({
    required this.sellerId,
    required this.sellerName,
    this.sellerPhotoUrl,
    required this.latitude,
    required this.longitude,
    required this.geohash,
    this.buildingId,
    this.pickupPlace,
    this.deliveryAvailable = false,
    this.deliveryRadiusKm,
    this.deliveryFee = 0,
    this.ingredients = '',
    this.caloriesPer100g,
    this.portionGrams,
    this.dietaryTags = const [],
    this.allergens = const [],
    this.addons = const [],
    this.existingImageUrls = const [],
  });

  @override
  List<Object?> get props => [
    sellerId,
    sellerName,
    sellerPhotoUrl,
    latitude,
    longitude,
    geohash,
    buildingId,
    pickupPlace,
    deliveryAvailable,
    deliveryRadiusKm,
    deliveryFee,
    ingredients,
    caloriesPer100g,
    portionGrams,
    dietaryTags,
    allergens,
    addons,
    existingImageUrls,
  ];
}
