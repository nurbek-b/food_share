import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/theme_context.dart';
import '../../domain/entities/batch_entity.dart';
import 'dish_details_section.dart';

/// Read-only dish details on the detail page: ready time, portion, calories,
/// composition, dietary tags, allergens and add-ons.
class DishDetailsView extends StatelessWidget {
  const DishDetailsView({super.key, required this.batch});

  final BatchEntity batch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loc = MaterialLocalizations.of(context);
    final t = batch.availabilityTime;
    final ready =
        '${loc.formatMediumDate(t)} · '
        '${loc.formatTimeOfDay(TimeOfDay.fromDateTime(t), alwaysUse24HourFormat: true)}';
    final grams = batch.portionGrams;
    final cal = batch.caloriesPer100g;

    final rows = <Widget>[
      _row(context, Icons.schedule, l10n.readyAt, ready),
      if (grams != null)
        _row(
          context,
          Icons.scale_outlined,
          l10n.portionView,
          '$grams ${l10n.gramsUnit}',
        ),
      if (cal != null)
        _row(
          context,
          Icons.local_fire_department_outlined,
          l10n.caloriesLabel,
          grams != null
              ? '${l10n.caloriesView('$cal')} · ${l10n.caloriesPerPortion('${(cal * grams / 100).round()}')}'
              : l10n.caloriesView('$cal'),
        ),
      if (batch.ingredients.isNotEmpty)
        _row(
          context,
          Icons.restaurant_menu,
          l10n.ingredientsView,
          batch.ingredients,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...rows,
        if (batch.dietaryTags.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final k in batch.dietaryTags)
                Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text(dietaryTagLabel(context, k)),
                ),
            ],
          ),
        ],
        if (batch.allergens.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            l10n.allergensTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final k in batch.allergens)
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: const Icon(Icons.warning_amber_rounded, size: 16),
                  label: Text(allergenLabel(context, k)),
                ),
            ],
          ),
        ],
        if (batch.addons.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(l10n.addonsTitle, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          for (final a in batch.addons)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: Text(a.name)),
                  Text('+${formatSom(a.price.toDouble())}'),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _row(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: context.cs.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: TextStyle(color: context.cs.onSurfaceVariant),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
