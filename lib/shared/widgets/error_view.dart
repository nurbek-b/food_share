import 'package:flutter/material.dart';

import '../../core/errors/error_mapper.dart';
import '../../l10n/l10n.dart';
import '../../shared/theme/theme_context.dart';

/// Standard error state — used whenever a BLoC emits a failure state, so
/// every screen has a consistent, offline-safe fallback UI.
class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final ErrorKind? kind;

  const ErrorView({super.key, required this.message, this.onRetry, this.kind});

  static IconData _icon(ErrorKind? kind) {
    switch (kind) {
      case ErrorKind.network:
      case ErrorKind.timeout:
        return Icons.wifi_off_rounded;
      case ErrorKind.indexBuilding:
        return Icons.hourglass_top_rounded;
      case ErrorKind.permission:
      case ErrorKind.sessionExpired:
        return Icons.lock_outline_rounded;
      case ErrorKind.notFound:
        return Icons.search_off_rounded;
      case ErrorKind.locationDisabled:
      case ErrorKind.locationDenied:
        return Icons.location_off_outlined;
      default:
        return Icons.error_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icon(kind), size: 40, color: context.cs.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.cs.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              TextButton(
                onPressed: onRetry,
                child: Text(context.l10n.tryAgain),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
