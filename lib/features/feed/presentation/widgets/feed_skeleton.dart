import 'package:flutter/material.dart';

import '../../../../shared/theme/theme_context.dart';
import 'batch_feed_card.dart';

/// Placeholder shown while the first page of the feed loads: the same card
/// proportions as [BatchFeedCard], so the layout does not jump when real
/// dishes arrive. A slow pulse (off when the system asks to reduce motion)
/// tells the user something is happening.
class FeedSkeleton extends StatefulWidget {
  const FeedSkeleton({super.key});

  @override
  State<FeedSkeleton> createState() => _FeedSkeletonState();
}

class _FeedSkeletonState extends State<FeedSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.cs.surfaceContainerHighest;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) {
          final color = Color.lerp(
            base,
            context.cs.surfaceContainerHigh,
            _pulse.value,
          )!;
          return ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: AspectRatio(
                    aspectRatio: kFeedCardAspect,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ColoredBox(color: color),
                        Positioned(
                          left: 16,
                          right: 72,
                          bottom: 74,
                          child: _bar(context, 0.7, 20),
                        ),
                        Positioned(
                          left: 16,
                          right: 120,
                          bottom: 48,
                          child: _bar(context, 0.4, 14),
                        ),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 14,
                          child: _bar(context, 0.5, 44),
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

  Widget _bar(BuildContext context, double alpha, double height) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.cs.surface.withValues(alpha: alpha * 0.6),
      borderRadius: BorderRadius.circular(height > 30 ? 16 : 6),
    ),
    child: SizedBox(height: height),
  );
}
