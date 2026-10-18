import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/domain/usecases/auth_usecases.dart';

/// Opens the seller's payment QR for the buyer. If the seller hasn't
/// uploaded one, tells the buyer to ask about payment in the chat.
Future<void> showSellerPaymentQr(BuildContext context, String sellerId) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final result = await sl<GetUserProfile>()(sellerId);
  if (!context.mounted) return;
  final url = result.fold((_) => null, (u) => u.paymentQrUrl);
  if (url == null || url.isEmpty) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.paymentQrMissing)));
    return;
  }
  await showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.paymentQrTitle,
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              l10n.paymentQrBuyerHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(ctx).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: InteractiveViewer(
                maxScale: 5,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.contain,
                    placeholder: (_, _) => const SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (_, _, _) =>
                        const Icon(Icons.broken_image_outlined, size: 48),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.close),
            ),
          ],
        ),
      ),
    ),
  );
}
