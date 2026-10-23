import 'package:flutter/material.dart';

import '../../domain/entities/batch_entity.dart';

const kDietaryTags = [
  'halal',
  'vegetarian',
  'vegan',
  'glutenFree',
  'lactoseFree',
  'sugarFree',
];
const kAllergens = [
  'gluten',
  'milk',
  'eggs',
  'nuts',
  'peanuts',
  'fish',
  'shellfish',
  'soy',
  'sesame',
];
const kMaxAddons = 5;

class AddonDraft {
  AddonDraft({String name = '', String price = ''})
    : name = TextEditingController(text: name),
      price = TextEditingController(text: price);

  final TextEditingController name;
  final TextEditingController price;

  bool get isBlank => name.text.trim().isEmpty && price.text.trim().isEmpty;
  bool get isValid {
    final p = int.tryParse(price.text.trim());
    return name.text.trim().isNotEmpty &&
        name.text.trim().length <= 40 &&
        p != null &&
        p >= 0 &&
        p <= 9999;
  }

  void dispose() {
    name.dispose();
    price.dispose();
  }
}

/// Form state for the dish "details" block (shared by create + edit pages).
class DishDetailsForm {
  DishDetailsForm({BatchEntity? initial})
    : ingredients = TextEditingController(text: initial?.ingredients ?? ''),
      calories = TextEditingController(
        text: initial?.caloriesPer100g?.toString() ?? '',
      ),
      grams = TextEditingController(
        text: initial?.portionGrams?.toString() ?? '',
      ),
      tags = {...?initial?.dietaryTags},
      allergens = {...?initial?.allergens},
      addons = [
        for (final a in initial?.addons ?? const <BatchAddon>[])
          AddonDraft(name: a.name, price: a.price.toString()),
      ];

  final TextEditingController ingredients;
  final TextEditingController calories;
  final TextEditingController grams;
  final Set<String> tags;
  final Set<String> allergens;
  final List<AddonDraft> addons;

  /// Copies every field of [b] into the form (used by "repeat last dish").
  void fillFrom(BatchEntity b) {
    ingredients.text = b.ingredients;
    calories.text = b.caloriesPer100g?.toString() ?? '';
    grams.text = b.portionGrams?.toString() ?? '';
    tags
      ..clear()
      ..addAll(b.dietaryTags);
    allergens
      ..clear()
      ..addAll(b.allergens);
    for (final a in addons) {
      a.dispose();
    }
    addons
      ..clear()
      ..addAll([
        for (final a in b.addons)
          AddonDraft(name: a.name, price: a.price.toString()),
      ]);
  }

  bool get ingredientsOk {
    final n = ingredients.text.trim().length;
    return n >= 3 && n <= 300;
  }

  int? get gramsValue => int.tryParse(grams.text.trim());
  bool get gramsOk {
    final g = gramsValue;
    return g != null && g >= 10 && g <= 5000;
  }

  int? get caloriesValue => int.tryParse(calories.text.trim());
  bool get caloriesOk {
    if (calories.text.trim().isEmpty) return true;
    final c = caloriesValue;
    return c != null && c >= 1 && c <= 900;
  }

  bool get addonsOk => addons.every((a) => a.isBlank || a.isValid);

  bool get isValid => ingredientsOk && gramsOk && caloriesOk && addonsOk;

  List<BatchAddon> get addonList => [
    for (final a in addons)
      if (!a.isBlank && a.isValid)
        BatchAddon(
          name: a.name.text.trim(),
          price: int.parse(a.price.text.trim()),
        ),
  ];

  void dispose() {
    ingredients.dispose();
    calories.dispose();
    grams.dispose();
    for (final a in addons) {
      a.dispose();
    }
  }
}
