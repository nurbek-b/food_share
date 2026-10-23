import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/theme_context.dart';
import 'dish_details_form.dart';

String dietaryTagLabel(BuildContext context, String key) {
  final l = context.l10n;
  return switch (key) {
    'halal' => l.tagHalal,
    'vegetarian' => l.tagVegetarian,
    'vegan' => l.tagVegan,
    'glutenFree' => l.tagGlutenFree,
    'lactoseFree' => l.tagLactoseFree,
    'sugarFree' => l.tagSugarFree,
    _ => key,
  };
}

String allergenLabel(BuildContext context, String key) {
  final l = context.l10n;
  return switch (key) {
    'gluten' => l.allergenGluten,
    'milk' => l.allergenMilk,
    'eggs' => l.allergenEggs,
    'nuts' => l.allergenNuts,
    'peanuts' => l.allergenPeanuts,
    'fish' => l.allergenFish,
    'shellfish' => l.allergenShellfish,
    'soy' => l.allergenSoy,
    'sesame' => l.allergenSesame,
    _ => key,
  };
}

/// "Price includes packaging" reminder shown next to the price field.
class PackagingNotice extends StatelessWidget {
  const PackagingNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline, size: 18, color: context.cs.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            context.l10n.packagingNotice,
            style: TextStyle(color: context.cs.onSurfaceVariant, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class DishDetailsSection extends StatelessWidget {
  const DishDetailsSection({
    super.key,
    required this.form,
    required this.showError,
    required this.onChanged,
  });

  final DishDetailsForm form;
  final bool showError;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        TextField(
          controller: form.ingredients,
          maxLines: 3,
          maxLength: 300,
          onChanged: (_) => onChanged(),
          decoration: InputDecoration(
            labelText: l10n.ingredientsLabel,
            errorText: showError && !form.ingredientsOk
                ? l10n.ingredientsError
                : null,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: form.grams,
                keyboardType: TextInputType.number,
                inputFormatters: digits,
                onChanged: (_) => onChanged(),
                decoration: InputDecoration(
                  labelText: l10n.portionGramsLabel,
                  errorText: showError && !form.gramsOk
                      ? l10n.portionGramsError
                      : null,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: form.calories,
                keyboardType: TextInputType.number,
                inputFormatters: digits,
                onChanged: (_) => onChanged(),
                decoration: InputDecoration(
                  labelText: l10n.caloriesLabel,
                  errorText: showError && !form.caloriesOk
                      ? l10n.caloriesError
                      : null,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.dietaryTitle, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final k in kDietaryTags)
              FilterChip(
                label: Text(dietaryTagLabel(context, k)),
                selected: form.tags.contains(k),
                onSelected: (v) {
                  v ? form.tags.add(k) : form.tags.remove(k);
                  onChanged();
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          l10n.allergensTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final k in kAllergens)
              FilterChip(
                label: Text(allergenLabel(context, k)),
                selected: form.allergens.contains(k),
                onSelected: (v) {
                  v ? form.allergens.add(k) : form.allergens.remove(k);
                  onChanged();
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.addonsTitle, style: Theme.of(context).textTheme.titleSmall),
        Text(
          l10n.addonsHint,
          style: TextStyle(color: context.cs.onSurfaceVariant, fontSize: 13),
        ),
        for (final a in form.addons)
          Padding(
            key: ObjectKey(a),
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: a.name,
                    maxLength: 40,
                    onChanged: (_) => onChanged(),
                    decoration: InputDecoration(
                      labelText: l10n.addonName,
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: a.price,
                    keyboardType: TextInputType.number,
                    inputFormatters: digits,
                    onChanged: (_) => onChanged(),
                    decoration: InputDecoration(
                      labelText: l10n.addonPrice,
                      suffixText: 'сом',
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    form.addons.remove(a);
                    a.dispose();
                    onChanged();
                  },
                ),
              ],
            ),
          ),
        if (showError && !form.addonsOk)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l10n.addonError,
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
        if (form.addons.length < kMaxAddons)
          TextButton.icon(
            onPressed: () {
              form.addons.add(AddonDraft());
              onChanged();
            },
            icon: const Icon(Icons.add),
            label: Text(l10n.addonAdd),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}
