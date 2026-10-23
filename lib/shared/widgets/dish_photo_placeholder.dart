import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../theme/theme_context.dart';

/// Shown instead of a photo while a dish has none yet (sellers often publish
/// before the dish is cooked).
class DishPhotoPlaceholder extends StatelessWidget {
  const DishPhotoPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    return Container(
      color: cs.surfaceContainerHighest,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.restaurant_outlined, size: 44, color: cs.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(
            context.l10n.photoPlaceholderText,
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
