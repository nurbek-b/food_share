/// App-wide tunables that aren't worth a remote config for an MVP.
class AppConstants {
  AppConstants._();

  static const String supportEmail = 'foto.nurbek@gmail.com';
  static const String supportPhone = '+996708206176';
  static const String supportTelegram = '@nurbek_batyrzhan';
  static const String supportTelegramUrl = 'https://t.me/nurbek_batyrzhan';

  /// "Any distance": large enough to cover a whole city, so by default the
  /// feed/map list every dish and the buyer narrows it down with the radius
  /// filter.
  static const double allRadiusMeters = 100000;

  /// Default radius for the nearby feed/map, in meters.
  static const double defaultFeedRadiusMeters = allRadiusMeters;

  /// Radius choices offered in the feed filter (meters).
  static const List<double> feedRadiusOptionsMeters = [
    1000,
    3000,
    5000,
    10000,
    20000,
    allRadiusMeters,
  ];

  /// Default radius of the map tab (the circle drawn around the user).
  static const double defaultMapRadiusMeters = 5000;

  static const int commentsPageSize = 50;

  /// Dish types, in the order shown in the feed filter and the dish form.
  static const List<String> batchCategories = [
    'first',
    'second',
    'snack',
    'soup',
    'salad',
    'pastry',
    'cake',
    'drink',
    'dessert',
  ];

  /// Freshness thresholds — see FreshnessCalculator for how these map to
  /// the badge shown on a batch (Just cooked / Hot / Fresh today / Aging).
  static const Duration justCookedWindow = Duration(minutes: 30);
  static const Duration hotWindow = Duration(hours: 2);
  static const Duration freshTodayWindow = Duration(hours: 8);
}
