import '../core/utils/freshness_calculator.dart';
import '../core/utils/geo_utils.dart';
import '../features/batch/domain/entities/batch_entity.dart';
import '../features/order/domain/entities/order_entity.dart';
import 'app_localizations.dart';

extension LocalizedFreshnessStatus on FreshnessStatus {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    FreshnessStatus.justCooked => l10n.justCooked,
    FreshnessStatus.hot => l10n.hot,
    FreshnessStatus.freshToday => l10n.freshToday,
    FreshnessStatus.aging => l10n.aging,
    FreshnessStatus.soldOut => l10n.soldOut,
  };
}

extension LocalizedBatchStatus on BatchStatus {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    BatchStatus.planned => l10n.planned,
    BatchStatus.cooking => l10n.cooking,
    BatchStatus.available => l10n.available,
    BatchStatus.soldOut => l10n.soldOut,
    BatchStatus.paused => l10n.batchPaused,
  };
}

extension LocalizedOrderStatus on OrderStatus {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    OrderStatus.pending => l10n.orderStatusPending,
    OrderStatus.accepted => l10n.orderStatusAccepted,
    OrderStatus.declined => l10n.orderStatusDeclined,
    OrderStatus.onTheWay => l10n.orderStatusOnTheWay,
    OrderStatus.completed => l10n.orderStatusCompleted,
    OrderStatus.cancelled => l10n.orderStatusCancelled,
    OrderStatus.expired => l10n.orderStatusExpired,
    OrderStatus.noShow => l10n.orderStatusNoShow,
  };
}

extension LocalizedDistanceTier on DistanceTier {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    DistanceTier.sameBuilding => l10n.sameBuilding,
    DistanceTier.walkable => l10n.walkingDistance,
    DistanceTier.nearby => l10n.nearby,
    DistanceTier.far => l10n.aBitFurther,
  };
}

String localizedBatchCategory(AppLocalizations l10n, String category) =>
    switch (category) {
      'first' => l10n.categoryFirst,
      'main' || 'second' => l10n.categorySecond,
      'soup' => l10n.categorySoup,
      'salad' => l10n.categorySalad,
      'pastry' => l10n.categoryPastry,
      'cake' => l10n.categoryCake,
      'dessert' => l10n.categoryDessert,
      'snack' => l10n.categorySnack,
      'drink' => l10n.categoryDrink,
      _ => l10n.categoryOther,
    };

/// Why a batch can't be ordered right now ("Распродано" / "Приостановлено"),
/// or null when it can. Unavailable batches stay visible in the feed and on
/// the map, marked with this reason.
String? batchUnavailableReason(AppLocalizations l10n, BatchEntity batch) {
  if (batch.isOrderable) return null;
  return batch.status == BatchStatus.paused ? l10n.batchPaused : l10n.soldOut;
}

/// "850 м" below one kilometre, "1 км" / "2,5 км" from there on.
String formatDistance(AppLocalizations l10n, double meters) {
  if (meters < 1000) return l10n.distanceM('${meters.round()}');
  final km = (meters / 1000 * 10).round() / 10;
  final text = km == km.roundToDouble()
      ? km.round().toString()
      : km.toString().replaceAll('.', ',');
  return l10n.distanceKm(text);
}
