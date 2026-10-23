import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/localized_labels.dart';
import '../../../../shared/theme/app_colors.dart';

/// Legacy "main" dishes count as "second".
String normalizeDishType(String c) => c == 'main' ? 'second' : c;

bool isDishType(String c) =>
    AppConstants.batchCategories.contains(normalizeDishType(c));

/// Dish type selector (first, second, soup, ...) for the dish forms.
class DishTypePicker extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  final bool showError;
  const DishTypePicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.showError = false,
  });

  @override
  Widget build(BuildContext context) {
    final current = normalizeDishType(selected);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.dishType,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final c in AppConstants.batchCategories)
              ChoiceChip(
                label: Text(localizedBatchCategory(context.l10n, c)),
                selected: current == c,
                onSelected: (_) => onChanged(c),
              ),
          ],
        ),
        if (showError && !isDishType(selected))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              context.l10n.dishTypeRequired,
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
