import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/config/share_config.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/l10n.dart';
import '../domain/entities/batch_entity.dart';

/// Opens the system share sheet (messengers, social apps) for a dish.
/// [anchorContext] is the context of the tapped button — iPad needs its
/// position for the share popover.
Future<void> shareBatch(BuildContext anchorContext, BatchEntity batch) {
  final box = anchorContext.findRenderObject() as RenderBox?;
  final text = anchorContext.l10n.shareDishMessage(
    batch.title,
    formatSom(batch.price),
    batch.sellerName,
  );
  return Share.share(
    '$text\n${batchShareUrl(batch.id)}',
    subject: batch.title,
    sharePositionOrigin: box == null || !box.hasSize
        ? null
        : box.localToGlobal(Offset.zero) & box.size,
  );
}
