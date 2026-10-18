import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/localized_labels.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/glass.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../batch/domain/entities/batch_entity.dart';
import '../../../batch/domain/usecases/batch_usecases.dart';
import '../../../batch/presentation/widgets/comments_sheet.dart';
import '../../../notifications/notifications_cubit.dart';
import '../../../order/presentation/widgets/order_banners.dart';
import '../../../safety/blocked_cubit.dart';
import '../bloc/feed_bloc.dart';
import '../widgets/batch_feed_card.dart';
import '../../../../shared/theme/theme_context.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  @override
  void initState() {
    super.initState();
    context.read<FeedBloc>().add(const FeedStarted());
  }

  double? _distanceTo(BatchEntity batch, double userLat, double userLng) {
    return GeoUtils.haversineMeters(
      lat1: userLat,
      lon1: userLng,
      lat2: batch.latitude,
      lon2: batch.longitude,
    );
  }

  /// Height of the floating glass header; the feed scrolls underneath it, so
  /// the list starts this far down and slides up beneath the controls.
  double _topInset = 0;

  /// Keys for the always-visible part (title + order banners) and for the
  /// filter rows, which collapse while the user scrolls down the feed. The
  /// list inset always assumes the filters are expanded, so collapsing them
  /// never makes the content jump.
  final _topKey = GlobalKey();
  final _filtersKey = GlobalKey();
  bool _filtersVisible = true;

  void _measureHeader() {
    final top = _topKey.currentContext?.findRenderObject() as RenderBox?;
    final filters =
        _filtersKey.currentContext?.findRenderObject() as RenderBox?;
    if (top == null || !top.hasSize || filters == null || !filters.hasSize) {
      return;
    }
    final h =
        top.size.height +
        filters.size.height +
        MediaQuery.paddingOf(context).top;
    if ((h - _topInset).abs() > 0.5 && mounted) setState(() => _topInset = h);
  }

  bool _onScroll(UserScrollNotification n) {
    if (n.depth != 0) return false;
    final atTop = n.metrics.pixels <= 24;
    final show = atTop || n.direction == ScrollDirection.forward
        ? true
        : n.direction == ScrollDirection.reverse
        ? false
        : _filtersVisible;
    if (show != _filtersVisible) setState(() => _filtersVisible = show);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureHeader());
    return Scaffold(
      body: BlocBuilder<FeedBloc, FeedState>(
        builder: (context, state) {
          return Stack(
            children: [
              Positioned.fill(child: _buildBody(context, state)),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Column(
                        key: _topKey,
                        mainAxisSize: MainAxisSize.min,
                        children: const [_TopBar(), OrderBanners()],
                      ),
                      // Filters slide away while scrolling down the feed and
                      // return on the way back up.
                      ClipRect(
                        child: AnimatedAlign(
                          alignment: Alignment.topCenter,
                          heightFactor: _filtersVisible ? 1 : 0,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: AnimatedOpacity(
                            opacity: _filtersVisible ? 1 : 0,
                            duration: const Duration(milliseconds: 180),
                            child: Column(
                              key: _filtersKey,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _FilterBar(state: state),
                                const SizedBox(height: 6),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, FeedState state) {
    if (state.isLoading && state.batches.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: _topInset),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (state.errorMessage != null && state.batches.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: _topInset),
        child: ErrorView(
          message: state.errorMessage!,
          onRetry: () => context.read<FeedBloc>().add(const FeedRefreshed()),
        ),
      );
    }
    final blocked = context.watch<BlockedCubit>().ids;
    final visible = state.visibleBatches
        .where((b) => !blocked.contains(b.sellerId))
        .toList();
    if (visible.isEmpty) {
      final filtered =
          state.categoryFilter != null ||
          state.availableOnly ||
          state.radiusMeters != AppConstants.defaultFeedRadiusMeters;
      return Padding(
        padding: EdgeInsets.only(top: _topInset),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  filtered ? Icons.filter_alt_off_outlined : Icons.restaurant,
                  size: 48,
                  color: context.cs.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text(
                  filtered
                      ? context.l10n.noBatchesForFilters
                      : context.l10n.noBatchesNearby,
                  textAlign: TextAlign.center,
                ),
                if (filtered) ...[
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () =>
                        context.read<FeedBloc>().add(const FeedFiltersReset()),
                    child: Text(context.l10n.resetFilters),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }
    return NotificationListener<UserScrollNotification>(
      onNotification: _onScroll,
      child: RefreshIndicator(
        edgeOffset: _topInset,
        onRefresh: () async =>
            context.read<FeedBloc>().add(const FeedRefreshed()),
        child: ListView.builder(
          // Cards run edge to edge: no horizontal inset.
          padding: EdgeInsets.fromLTRB(
            0,
            _topInset,
            0,
            MediaQuery.paddingOf(context).bottom + 16,
          ),
          // Build the footer (which asks for the next page) a bit before the
          // user actually reaches the end.
          cacheExtent: 1200,
          itemCount: visible.length + (state.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == visible.length) {
              return _LoadMoreFooter(loading: state.isLoadingMore);
            }
            final batch = visible[index];
            final userId = context.read<AuthBloc>().state.user?.id;
            return StreamBuilder<bool>(
              stream: userId == null
                  ? const Stream.empty()
                  : sl<BatchRepositoryLikeWatcher>().watch(
                      batchId: batch.id,
                      userId: userId,
                    ),
              builder: (context, likeSnapshot) {
                return BatchFeedCard(
                  batch: batch,
                  distanceMeters: state.userLat == null
                      ? null
                      : _distanceTo(batch, state.userLat!, state.userLng!),
                  isLiked: likeSnapshot.data ?? false,
                  isOwn: userId != null && batch.sellerId == userId,
                  onTap: () => context.push('/batch/${batch.id}'),
                  onBuyTap: () => context.push('/batch/${batch.id}'),
                  onCommentsTap: () => showCommentsSheet(context, batch),
                  onSellerTap: () => context.push('/seller/${batch.sellerId}'),
                  onLikeTap: () {
                    if (userId == null) return;
                    sl<ToggleLike>()(batchId: batch.id, userId: userId);
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final FeedState state;
  const _FilterBar({required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _CategoryChip(
                label: context.l10n.categoryAll,
                selected: state.categoryFilter == null,
                onTap: () => context.read<FeedBloc>().add(
                  const FeedCategoryFilterChanged(null),
                ),
              ),
              ...AppConstants.batchCategories.map(
                (c) => _CategoryChip(
                  label: localizedBatchCategory(context.l10n, c),
                  selected: state.categoryFilter == c,
                  onTap: () => context.read<FeedBloc>().add(
                    FeedCategoryFilterChanged(c),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _CategoryChip(
                label: context.l10n.availableOnly,
                selected: state.availableOnly,
                icon: Icons.check_circle_outline,
                onTap: () => context.read<FeedBloc>().add(
                  FeedAvailableOnlyToggled(!state.availableOnly),
                ),
              ),
              // Radius filter: a dropdown showing the current choice.
              _RadiusMenu(selected: state.radiusMeters),
            ],
          ),
        ),
      ],
    );
  }
}

/// Glass dropdown for the search radius ("5 км ▾") — opens a small menu.
class _RadiusMenu extends StatelessWidget {
  final double selected;
  const _RadiusMenu({required this.selected});

  String _label(BuildContext context, double meters) =>
      meters >= AppConstants.allRadiusMeters
      ? context.l10n.radiusAny
      : context.l10n.radiusKm('${(meters / 1000).round()}');

  @override
  Widget build(BuildContext context) {
    final active = selected != AppConstants.defaultFeedRadiusMeters;
    final fg = active ? Colors.white : context.cs.onSurface;
    return PopupMenuButton<double>(
      tooltip: '',
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      color: context.cs.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (m) => context.read<FeedBloc>().add(FeedRadiusChanged(m)),
      itemBuilder: (context) => [
        for (final m in AppConstants.feedRadiusOptionsMeters)
          PopupMenuItem<double>(
            value: m,
            height: 40,
            child: Row(
              children: [
                Expanded(child: Text(_label(context, m))),
                if (m == selected)
                  Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: context.cs.primary,
                  ),
              ],
            ),
          ),
      ],
      child: GlassSurface(
        radius: 12,
        tint: active ? AppColors.primary : context.palette.glassTint,
        opacity: active ? 0.8 : 0.6,
        blur: 16,
        shadow: false,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          height: 34,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.social_distance, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(
                _label(context, selected),
                style: TextStyle(
                  color: fg,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}

/// Glass filter chip: frosted white when idle, brand-green glass when
/// selected.
class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final IconData? icon;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : context.cs.onSurface;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GlassButton(
        onPressed: onTap,
        tint: selected ? AppColors.primary : context.palette.glassTint,
        opacity: selected ? 0.8 : 0.6,
        radius: 12,
        height: 34,
        // A shadow would be clipped by the horizontal list and show as a band.
        shadow: false,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Floating title pill + notifications button (replaces the AppBar so the
/// feed can scroll underneath).
class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Row(
        children: [
          GlassSurface(
            radius: 16,
            opacity: 0.6,
            blur: 16,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              context.l10n.appName,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: context.cs.primary,
              ),
            ),
          ),
          const Spacer(),
          BlocBuilder<NotificationsCubit, List<AppNotification>>(
            builder: (context, items) {
              final unread = items.where((n) => !n.read).length;
              return GlassButton(
                onPressed: () => context.push('/notifications'),
                radius: 14,
                height: 40,
                padding: EdgeInsets.zero,
                child: SizedBox(
                  width: 40,
                  child: Center(
                    child: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      child: Icon(
                        Icons.notifications_outlined,
                        color: context.cs.onSurface,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Last row of the endless list. Being built means the user scrolled close to
/// the end, so it asks the bloc for the next page; if a request already
/// finished without bringing anything visible (or failed), the button lets the
/// user ask again.
class _LoadMoreFooter extends StatefulWidget {
  final bool loading;
  const _LoadMoreFooter({required this.loading});

  @override
  State<_LoadMoreFooter> createState() => _LoadMoreFooterState();
}

class _LoadMoreFooterState extends State<_LoadMoreFooter> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<FeedBloc>().add(const FeedLoadMore());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: widget.loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : TextButton(
                onPressed: () =>
                    context.read<FeedBloc>().add(const FeedLoadMore()),
                child: Text(context.l10n.showMore),
              ),
      ),
    );
  }
}
