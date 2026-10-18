import '../constants/app_constants.dart';

enum FreshnessStatus { justCooked, hot, freshToday, aging, soldOut }

extension FreshnessStatusX on FreshnessStatus {
  String get label => switch (this) {
    FreshnessStatus.justCooked => 'Just cooked',
    FreshnessStatus.hot => 'Hot',
    FreshnessStatus.freshToday => 'Fresh today',
    FreshnessStatus.aging => 'Aging',
    FreshnessStatus.soldOut => 'Sold out',
  };
}

/// Freshness is always computed from `cookedAt`, never stored as a status
/// label — a batch cooked 20 minutes ago is "Just cooked" whether you look
/// at it now or in an hour it becomes "Hot" without any write happening.
class FreshnessCalculator {
  FreshnessCalculator._();

  static FreshnessStatus compute({
    required DateTime cookedAt,
    required int remainingQuantity,
  }) {
    if (remainingQuantity <= 0) return FreshnessStatus.soldOut;

    final age = DateTime.now().difference(cookedAt);
    if (age <= AppConstants.justCookedWindow) return FreshnessStatus.justCooked;
    if (age <= AppConstants.hotWindow) return FreshnessStatus.hot;
    if (age <= AppConstants.freshTodayWindow) return FreshnessStatus.freshToday;
    return FreshnessStatus.aging;
  }
}
