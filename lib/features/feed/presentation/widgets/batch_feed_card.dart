import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/localized_labels.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/cached_avatar.dart';
import '../../../../shared/widgets/dish_photo_placeholder.dart';
import '../../../../shared/widgets/glass.dart';
import '../../../../shared/widgets/stock_indicator.dart';
import '../../../batch/domain/entities/batch_entity.dart';
import '../../../batch/presentation/share_batch.dart';
import '../../../batch/presentation/widgets/batch_status_stepper.dart';
import '../../../batch/presentation/widgets/delivery_chip.dart';
import '../../../../shared/theme/theme_context.dart';

/// Width / height of a feed card. 0.9 keeps roughly half a screen per dish so
/// two are visible while scrolling (it used to be 3 / 4.1: one dish per
/// screen). Raise it for shorter cards, lower it for taller ones.
const double kFeedCardAspect = 0.9;

/// Full-bleed feed card: the photo / video poster fills the card and every
/// control floats over it on frosted-glass chips — seller on top, like and
/// comment counters on the right, title, price, stock and the order button
/// at the bottom.
class BatchFeedCard extends StatelessWidget {
  final BatchEntity batch;
  final double? distanceMeters;
  final VoidCallback onTap;
  final VoidCallback onLikeTap;
  final VoidCallback? onCommentsTap;
  final VoidCallback? onBuyTap;
  final VoidCallback? onSellerTap;
  final bool isLiked;

  /// The signed-in user is the seller: they can't order their own dish.
  final bool isOwn;

  const BatchFeedCard({
    super.key,
    required this.batch,
    required this.onTap,
    required this.onLikeTap,
    this.onCommentsTap,
    this.onBuyTap,
    this.onSellerTap,
    this.distanceMeters,
    this.isLiked = false,
    this.isOwn = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final unavailable = batchUnavailableReason(l10n, batch);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: AspectRatio(
        aspectRatio: kFeedCardAspect,
        child: GestureDetector(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.zero,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _FeedMedia(batch: batch),
                // Readability scrims: top for the seller chip, bottom for text.
                // Scrims must not swallow touches: the media underneath is
                // swipeable.
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0, 0.22, 0.5, 1],
                        colors: [
                          Color(0x99000000),
                          Color(0x00000000),
                          Color(0x00000000),
                          Color(0xE6000000),
                        ],
                      ),
                    ),
                  ),
                ),
                if (unavailable != null)
                  IgnorePointer(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.35),
                    ),
                  ),

                // ── top: seller chip + freshness ────────────────────────
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: _Glass(
                          radius: 20,
                          onTap: onSellerTap,
                          padding: const EdgeInsets.fromLTRB(5, 5, 14, 5),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CachedAvatar(imageUrl: batch.sellerPhotoUrl),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      batch.sellerName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    if (distanceMeters != null)
                                      Text(
                                        GeoUtils.classifyTier(
                                          distanceMeters!,
                                        ).localizedLabel(l10n),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 11,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      BatchStageChip(batch: batch),
                    ],
                  ),
                ),

                // ── right: like / comments / share (bare icons) ─────────
                Positioned(
                  right: 8,
                  bottom: 120,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ActionButton(
                        icon: isLiked ? Icons.favorite : Icons.favorite_border,
                        iconColor: isLiked ? AppColors.error : Colors.white,
                        label: _compact(batch.likesCount),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          onLikeTap();
                        },
                      ),
                      const SizedBox(height: 10),
                      _ActionButton(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: _compact(batch.commentsCount),
                        onTap: onCommentsTap ?? onTap,
                      ),
                      const SizedBox(height: 10),
                      Builder(
                        builder: (btnContext) => _ActionButton(
                          icon: Icons.ios_share,
                          onTap: () => shareBatch(btnContext, batch),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── bottom: title, price, stock, order button ──────────
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IgnorePointer(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 56),
                          child: Text(
                            batch.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                          ),
                        ),
                      ),
                      if (batch.description.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        IgnorePointer(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 56),
                            child: Text(
                              batch.description.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      DeliveryChip(batch: batch, onDark: true),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            formatSom(batch.price),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 10),
                          _Glass(
                            radius: 12,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            child: StockIndicator(
                              remainingQuantity: batch.remainingQuantity,
                              totalQuantity: batch.totalQuantity,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _BuyButton(
                        label: isOwn
                            ? l10n.ownDishLabel
                            : (unavailable ?? l10n.orderNow),
                        enabled: unavailable == null && !isOwn,
                        onTap: onBuyTap ?? onTap,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 999 → "999", 1200 → "1.2k".
  static String _compact(int n) {
    if (n < 1000) return '$n';
    final k = n / 1000;
    return '${k.toStringAsFixed(k >= 10 ? 0 : 1)}k';
  }
}

/// Swipeable media: photos first, then videos (same order as the detail
/// page). A video slide only loads and plays (muted, looping) while it is the
/// visible page, so a long feed never holds more than one player per card.
class _FeedMedia extends StatefulWidget {
  final BatchEntity batch;
  const _FeedMedia({required this.batch});

  @override
  State<_FeedMedia> createState() => _FeedMediaState();
}

class _FeedMediaState extends State<_FeedMedia> {
  int _index = 0;

  /// Card is mostly on screen — only then may a video play.
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final batch = widget.batch;
    final videos = batch.videoUrls.length;
    final total = videos + batch.imageUrls.length;
    if (total == 0) {
      return const DishPhotoPlaceholder();
    }
    return VisibilityDetector(
      key: ValueKey('feed-media-${batch.id}'),
      onVisibilityChanged: (info) {
        final v = info.visibleFraction >= 0.6;
        if (mounted && v != _visible) setState(() => _visible = v);
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Videos come first so a dish with a video autoplays right away.
          PageView.builder(
            itemCount: total,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) => i < videos
                ? _FeedVideo(
                    url: batch.videoUrls[i],
                    active: _visible && _index == i,
                  )
                : CachedNetworkImage(
                    imageUrl: batch.imageUrls[i - videos],
                    fit: BoxFit.cover,
                    // Decode at screen size, not at the 4000 px the camera
                    // produced: far less memory and no decode hitch per card.
                    memCacheWidth: (MediaQuery.sizeOf(context).width *
                            MediaQuery.devicePixelRatioOf(context))
                        .round(),
                    fadeInDuration: const Duration(milliseconds: 150),
                    fadeOutDuration: const Duration(milliseconds: 100),
                    placeholder: (_, _) =>
                        Container(color: context.cs.surfaceContainerHighest),
                    errorWidget: (_, _, _) => Container(
                      color: context.cs.surfaceContainerHighest,
                      child: const Icon(
                        Icons.broken_image_outlined,
                        color: Colors.grey,
                      ),
                    ),
                  ),
          ),
          if (total > 1)
            Positioned(
              top: 64,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < total; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: _index == i ? 16 : 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 2.5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: _index == i
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.5),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One video slide: loads when [active], plays muted on a loop, releases the
/// player when the user swipes away.
class _FeedVideo extends StatefulWidget {
  final String url;
  final bool active;
  const _FeedVideo({required this.url, required this.active});

  @override
  State<_FeedVideo> createState() => _FeedVideoState();
}

class _FeedVideoState extends State<_FeedVideo> {
  VideoPlayerController? _controller;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    if (widget.active) _start();
  }

  @override
  void didUpdateWidget(covariant _FeedVideo old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _start();
    if (!widget.active && old.active) _stop();
  }

  Future<void> _start() async {
    final c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controller = c;
    try {
      await c.initialize();
      await c.setVolume(0);
      await c.setLooping(true);
      await c.play();
      if (mounted && _controller == c) setState(() => _ready = true);
    } catch (_) {
      // Stay on the placeholder; the detail page can still try to play it.
    }
  }

  void _stop() {
    _controller?.dispose();
    _controller = null;
    if (mounted) setState(() => _ready = false);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    return Container(
      color: Colors.black,
      alignment: Alignment.center,
      child: _ready && c != null
          ? FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: c.value.size.width,
                height: c.value.size.height,
                child: VideoPlayer(c),
              ),
            )
          : Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.play_circle_outline,
                  color: Colors.white70,
                  size: 56,
                ),
                if (widget.active)
                  const SizedBox(
                    width: 64,
                    height: 64,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white54,
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Glass chip used for every control floating on the photo.
class _Glass extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const _Glass({
    required this.child,
    this.radius = 20,
    this.padding = EdgeInsets.zero,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      // No BackdropFilter here: these chips sit on every card of a scrolling
      // list, and live blur on each one is what made the feed stutter. A dark
      // translucent fill keeps the white text readable on any photo.
      child: GlassSurface(
        radius: radius,
        tint: Colors.black,
        opacity: 0.42,
        shadow: false,
        blurEnabled: false,
        padding: padding,
        child: child,
      ),
    );
  }
}

/// Round glass icon with an optional counter underneath (like, comments).
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String? label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.onTap,
    this.iconColor = Colors.white,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    const shadow = [Shadow(color: Color(0x99000000), blurRadius: 6)];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      // At least 44 x 44 px: the bare icons were far smaller than a thumb.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 24, shadows: shadow),
            if (label != null)
              Text(
                label!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  shadows: shadow,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Wide glass CTA; greyed with the reason ("Раскуплено" / "На паузе") when
/// the dish can't be ordered right now.
class _BuyButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _BuyButton({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: GlassButton(
        onPressed: enabled ? onTap : null,
        tint: enabled ? AppColors.accent : Colors.white,
        opacity: enabled ? 0.85 : 0.25,
        height: 42,
        radius: 14,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (enabled) ...[
              const Icon(
                Icons.shopping_bag_outlined,
                size: 20,
                color: AppColors.textPrimary,
              ),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: enabled ? AppColors.textPrimary : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
