import 'package:flutter/material.dart';

import '../../core/di/injection_container.dart';
import '../../l10n/l10n.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/widgets/app_primary_button.dart';
import 'review_service.dart';
import '../../shared/theme/theme_context.dart';

class StarRow extends StatelessWidget {
  final int rating;
  final double size;
  const StarRow({super.key, required this.rating, this.size = 18});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 1; i <= 5; i++)
        Icon(
          i <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: AppColors.accent,
        ),
    ],
  );
}

/// Opens the review sheet; returns true if a review was sent.
Future<bool> showReviewSheet(BuildContext context, String orderId) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ReviewSheet(orderId: orderId),
  );
  return sent == true;
}

class _ReviewSheet extends StatefulWidget {
  final String orderId;
  const _ReviewSheet({required this.orderId});

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  int _rating = 0;
  final _comment = TextEditingController();
  bool _sending = false;
  bool _tried = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _tried = true);
    if (_rating == 0) return;
    setState(() => _sending = true);
    try {
      await sl<ReviewService>().submit(
        orderId: widget.orderId,
        rating: _rating,
        comment: _comment.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.reportFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.reviewTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    iconSize: 40,
                    tooltip: '$i',
                    onPressed: () => setState(() => _rating = i),
                    icon: Icon(
                      i <= _rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: AppColors.accent,
                    ),
                  ),
              ],
            ),
            if (_tried && _rating == 0)
              Text(
                l10n.reviewPickRating,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            TextField(
              controller: _comment,
              maxLines: 3,
              maxLength: 500,
              decoration: InputDecoration(hintText: l10n.reviewCommentHint),
            ),
            const SizedBox(height: 8),
            AppPrimaryButton(
              label: l10n.reviewSend,
              isLoading: _sending,
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}

/// Average rating + latest reviews for the seller page.
class SellerReviewsSection extends StatelessWidget {
  final String sellerId;
  const SellerReviewsSection({super.key, required this.sellerId});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StreamBuilder<List<Review>>(
      stream: sl<ReviewService>().watchForSeller(sellerId),
      builder: (context, snap) {
        final items = snap.data ?? const <Review>[];
        if (items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              l10n.noReviewsYet,
              style: TextStyle(color: context.cs.onSurfaceVariant),
            ),
          );
        }
        final avg = items.fold<int>(0, (a, r) => a + r.rating) / items.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            Row(
              children: [
                Text(
                  l10n.reviewsTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(width: 8),
                StarRow(rating: avg.round()),
                const SizedBox(width: 6),
                Text(
                  '${avg.toStringAsFixed(1)} (${items.length})',
                  style: TextStyle(color: context.cs.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final r in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StarRow(rating: r.rating, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            [
                              r.buyerName,
                              r.batchTitle,
                            ].where((e) => e.isNotEmpty).join(' · '),
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (r.comment.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(r.comment),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
