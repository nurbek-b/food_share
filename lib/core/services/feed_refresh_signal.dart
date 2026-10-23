import 'package:flutter/foundation.dart';

/// Bumped when the dishes visible in the feed change (a dish was published or
/// edited). The feed page listens and reloads from the first page, so the
/// newest dish shows up at the top without a manual pull-to-refresh.
final ValueNotifier<int> feedRefreshSignal = ValueNotifier<int>(0);

void requestFeedRefresh() => feedRefreshSignal.value++;
