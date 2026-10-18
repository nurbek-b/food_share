import 'package:flutter/material.dart';

import '../../core/utils/freshness_calculator.dart';
import '../../l10n/l10n.dart';
import '../../l10n/localized_labels.dart';
import '../theme/app_colors.dart';

class FreshnessBadge extends StatelessWidget {
  final FreshnessStatus status;

  const FreshnessBadge({super.key, required this.status});

  Color get _color => switch (status) {
    FreshnessStatus.justCooked => AppColors.justCooked,
    FreshnessStatus.hot => AppColors.hot,
    FreshnessStatus.freshToday => AppColors.freshToday,
    FreshnessStatus.aging => AppColors.aging,
    FreshnessStatus.soldOut => AppColors.soldOut,
  };

  Color get _foregroundColor => switch (status) {
    FreshnessStatus.justCooked ||
    FreshnessStatus.hot ||
    FreshnessStatus.aging => AppColors.textPrimary,
    _ => AppColors.textOnDark,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.localizedLabel(context.l10n),
        style: TextStyle(
          color: _foregroundColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
