import 'package:flutter/material.dart';
import 'package:macro_target/data/tracking_storage.dart';

class ShortcutFoodEntry {
  const ShortcutFoodEntry({
    required this.macro,
    required this.category,
    required this.food,
    required this.servingMetric,
    required this.servingUs,
    required this.servingGrams,
    required this.protein,
    required this.fat,
    required this.carbs,
  });

  final String macro;
  final String category;
  final String food;
  final String servingMetric;
  final String servingUs;
  final double servingGrams;
  final double protein;
  final double fat;
  final double carbs;

  ShortcutFoodEntry scaled(double grams) {
    final double factor = grams <= 0 ? 0 : grams / servingGrams;
    return ShortcutFoodEntry(
      macro: macro,
      category: category,
      food: food,
      servingMetric: servingMetric,
      servingUs: servingUs,
      servingGrams: servingGrams,
      protein: protein * factor,
      fat: fat * factor,
      carbs: carbs * factor,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'category': category,
      'food': food,
      'servingGrams': servingGrams,
      'protein': protein,
      'fat': fat,
      'carbs': carbs,
    };
  }

  factory ShortcutFoodEntry.fromJson(Map<String, dynamic> json) {
    final double servingGrams =
        (json['servingGrams'] as num?)?.toDouble() ?? 100;
    return ShortcutFoodEntry(
      macro: '',
      category: json['category'] as String? ?? 'Custom',
      food: json['food'] as String? ?? '',
      servingMetric: '${servingGrams.toStringAsFixed(0)} g',
      servingUs: '${servingGrams.toStringAsFixed(0)} g',
      servingGrams: servingGrams,
      protein: (json['protein'] as num?)?.toDouble() ?? 0,
      fat: (json['fat'] as num?)?.toDouble() ?? 0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
    );
  }
}

class _ShortcutMacroGroup {
  const _ShortcutMacroGroup({
    required this.macro,
    required this.label,
    required this.categories,
  });

  final String macro;
  final String label;
  final List<_ShortcutCategory> categories;
}

class _ShortcutCategory {
  const _ShortcutCategory({
    required this.label,
    required this.items,
  });

  final String label;
  final List<ShortcutFoodEntry> items;
}

class _ShortcutSearchResult {
  const _ShortcutSearchResult({
    required this.category,
    required this.entry,
  });

  final _ShortcutCategory category;
  final ShortcutFoodEntry entry;
}

/// All selectable category labels, in catalog order, with 'Custom' guaranteed last.
List<String> _allCategoryLabels() {
  final List<String> labels = <String>[];
  for (final _ShortcutMacroGroup group in _shortcutMacroGroups) {
    for (final _ShortcutCategory category in group.categories) {
      if (!labels.contains(category.label)) {
        labels.add(category.label);
      }
    }
  }
  if (!labels.contains('Custom')) {
    labels.add('Custom');
  }
  return labels;
}

const List<_ShortcutMacroGroup> _shortcutMacroGroups = <_ShortcutMacroGroup>[
  _ShortcutMacroGroup(
    macro: 'P',
    label: 'Protein',
    categories: <_ShortcutCategory>[
      _ShortcutCategory(
        label: 'Beef',
        items: <ShortcutFoodEntry>[
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Beef',
            food: 'Ground beef 90%',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 26,
            fat: 10,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Beef',
            food: 'Sirloin steak',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 29,
            fat: 9,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Beef',
            food: 'Beef roast',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 30,
            fat: 8,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Beef',
            food: 'Lean beef mince',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 31,
            fat: 7,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Beef',
            food: 'Steak strips',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 28,
            fat: 11,
            carbs: 0,
          ),
        ],
      ),
      _ShortcutCategory(
        label: 'Poultry',
        items: <ShortcutFoodEntry>[
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Poultry',
            food: 'Chicken breast',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 31,
            fat: 4,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Poultry',
            food: 'Turkey breast',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 30,
            fat: 2,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Poultry',
            food: 'Chicken thigh',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 23,
            fat: 10,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Poultry',
            food: 'Ground turkey',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 22,
            fat: 8,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Poultry',
            food: 'Duck breast',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 24,
            fat: 18,
            carbs: 0,
          ),
        ],
      ),
      _ShortcutCategory(
        label: 'Fish',
        items: <ShortcutFoodEntry>[
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Fish',
            food: 'Salmon',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 22,
            fat: 13,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Fish',
            food: 'Tuna',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 30,
            fat: 1,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Fish',
            food: 'Cod',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 18,
            fat: 1,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Fish',
            food: 'White fish',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 20,
            fat: 2,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Fish',
            food: 'Shrimp',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 24,
            fat: 1,
            carbs: 0,
          ),
        ],
      ),
      _ShortcutCategory(
        label: 'Egg',
        items: <ShortcutFoodEntry>[
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Egg',
            food: 'Whole egg',
            servingMetric: '1 large',
            servingUs: '1 large',
            servingGrams: 50,
            protein: 6,
            fat: 5,
            carbs: 1,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Egg',
            food: 'Egg whites',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 11,
            fat: 0,
            carbs: 1,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Egg',
            food: 'Egg yolk',
            servingMetric: '1 large',
            servingUs: '1 large',
            servingGrams: 18,
            protein: 2,
            fat: 5,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Egg',
            food: 'Omelet mix',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 13,
            fat: 9,
            carbs: 2,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Egg',
            food: 'Scrambled egg',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 12,
            fat: 9,
            carbs: 1,
          ),
        ],
      ),
      _ShortcutCategory(
        label: 'Processed',
        items: <ShortcutFoodEntry>[
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Processed',
            food: 'Turkey bacon',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 25,
            fat: 16,
            carbs: 2,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Processed',
            food: 'Ham',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 15,
            fat: 5,
            carbs: 1,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Processed',
            food: 'Deli turkey',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 18,
            fat: 4,
            carbs: 2,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Processed',
            food: 'Sausage',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 17,
            fat: 24,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'P',
            category: 'Processed',
            food: 'Bacon',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 37,
            fat: 42,
            carbs: 1,
          ),
        ],
      ),
    ],
  ),
  _ShortcutMacroGroup(
    macro: 'F',
    label: 'Fat',
    categories: <_ShortcutCategory>[
      _ShortcutCategory(
        label: 'Oils',
        items: <ShortcutFoodEntry>[
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Oils',
            food: 'Olive oil',
            servingMetric: '14 g',
            servingUs: '1 tbsp',
            servingGrams: 14,
            protein: 0,
            fat: 14,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Oils',
            food: 'Avocado oil',
            servingMetric: '14 g',
            servingUs: '1 tbsp',
            servingGrams: 14,
            protein: 0,
            fat: 14,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Oils',
            food: 'Coconut oil',
            servingMetric: '14 g',
            servingUs: '1 tbsp',
            servingGrams: 14,
            protein: 0,
            fat: 14,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Oils',
            food: 'Canola oil',
            servingMetric: '14 g',
            servingUs: '1 tbsp',
            servingGrams: 14,
            protein: 0,
            fat: 14,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Oils',
            food: 'Walnut oil',
            servingMetric: '14 g',
            servingUs: '1 tbsp',
            servingGrams: 14,
            protein: 0,
            fat: 14,
            carbs: 0,
          ),
        ],
      ),
      _ShortcutCategory(
        label: 'Cheese',
        items: <ShortcutFoodEntry>[
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Cheese',
            food: 'Cheddar',
            servingMetric: '28 g',
            servingUs: '1 oz',
            servingGrams: 28,
            protein: 7,
            fat: 9,
            carbs: 1,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Cheese',
            food: 'Feta',
            servingMetric: '28 g',
            servingUs: '1 oz',
            servingGrams: 28,
            protein: 4,
            fat: 6,
            carbs: 1,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Cheese',
            food: 'Parmesan',
            servingMetric: '28 g',
            servingUs: '1 oz',
            servingGrams: 28,
            protein: 10,
            fat: 8,
            carbs: 1,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Cheese',
            food: 'Goat cheese',
            servingMetric: '28 g',
            servingUs: '1 oz',
            servingGrams: 28,
            protein: 6,
            fat: 7,
            carbs: 1,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Cheese',
            food: 'Mozzarella',
            servingMetric: '28 g',
            servingUs: '1 oz',
            servingGrams: 28,
            protein: 7,
            fat: 6,
            carbs: 1,
          ),
        ],
      ),
      _ShortcutCategory(
        label: 'Nuts',
        items: <ShortcutFoodEntry>[
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Nuts',
            food: 'Almonds',
            servingMetric: '28 g',
            servingUs: '1 oz',
            servingGrams: 28,
            protein: 6,
            fat: 14,
            carbs: 6,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Nuts',
            food: 'Peanuts',
            servingMetric: '28 g',
            servingUs: '1 oz',
            servingGrams: 28,
            protein: 7,
            fat: 14,
            carbs: 4,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Nuts',
            food: 'Walnuts',
            servingMetric: '28 g',
            servingUs: '1 oz',
            servingGrams: 28,
            protein: 6,
            fat: 18,
            carbs: 4,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Nuts',
            food: 'Cashews',
            servingMetric: '28 g',
            servingUs: '1 oz',
            servingGrams: 28,
            protein: 5,
            fat: 13,
            carbs: 8,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Nuts',
            food: 'Pecans',
            servingMetric: '28 g',
            servingUs: '1 oz',
            servingGrams: 28,
            protein: 3,
            fat: 18,
            carbs: 4,
          ),
        ],
      ),
      _ShortcutCategory(
        label: 'Processed',
        items: <ShortcutFoodEntry>[
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Processed',
            food: 'Bacon',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 37,
            fat: 42,
            carbs: 1,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Processed',
            food: 'Sausage',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 17,
            fat: 24,
            carbs: 0,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Processed',
            food: 'Turkey bacon',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 25,
            fat: 16,
            carbs: 2,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Processed',
            food: 'Ham',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 15,
            fat: 5,
            carbs: 1,
          ),
          ShortcutFoodEntry(
            macro: 'F',
            category: 'Processed',
            food: 'Hot dog',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 13,
            fat: 20,
            carbs: 2,
          ),
        ],
      ),
    ],
  ),
  _ShortcutMacroGroup(
    macro: 'C',
    label: 'Carbs',
    categories: <_ShortcutCategory>[
      _ShortcutCategory(
        label: 'Fruit',
        items: <ShortcutFoodEntry>[
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Fruit',
            food: 'Banana',
            servingMetric: '1 medium',
            servingUs: '1 medium',
            servingGrams: 118,
            protein: 1,
            fat: 0,
            carbs: 27,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Fruit',
            food: 'Apple',
            servingMetric: '1 medium',
            servingUs: '1 medium',
            servingGrams: 182,
            protein: 0,
            fat: 0,
            carbs: 25,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Fruit',
            food: 'Blueberries',
            servingMetric: '100 g',
            servingUs: '2/3 cup',
            servingGrams: 100,
            protein: 1,
            fat: 0,
            carbs: 14,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Fruit',
            food: 'Orange',
            servingMetric: '1 medium',
            servingUs: '1 medium',
            servingGrams: 131,
            protein: 1,
            fat: 0,
            carbs: 15,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Fruit',
            food: 'Grapes',
            servingMetric: '100 g',
            servingUs: '3/4 cup',
            servingGrams: 100,
            protein: 1,
            fat: 0,
            carbs: 18,
          ),
        ],
      ),
      _ShortcutCategory(
        label: 'Vegetables',
        items: <ShortcutFoodEntry>[
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Vegetables',
            food: 'Sweet potato',
            servingMetric: '100 g',
            servingUs: '1 small',
            servingGrams: 100,
            protein: 2,
            fat: 0,
            carbs: 21,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Vegetables',
            food: 'White potato',
            servingMetric: '100 g',
            servingUs: '1 small',
            servingGrams: 100,
            protein: 2,
            fat: 0,
            carbs: 20,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Vegetables',
            food: 'Broccoli',
            servingMetric: '100 g',
            servingUs: '1 cup',
            servingGrams: 100,
            protein: 3,
            fat: 0,
            carbs: 7,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Vegetables',
            food: 'Spinach',
            servingMetric: '100 g',
            servingUs: '2 cups',
            servingGrams: 100,
            protein: 3,
            fat: 0,
            carbs: 4,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Vegetables',
            food: 'Bell pepper',
            servingMetric: '100 g',
            servingUs: '1 large',
            servingGrams: 100,
            protein: 1,
            fat: 0,
            carbs: 6,
          ),
        ],
      ),
      _ShortcutCategory(
        label: 'Grains',
        items: <ShortcutFoodEntry>[
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Grains',
            food: 'Cooked rice',
            servingMetric: '100 g',
            servingUs: '1/2 cup',
            servingGrams: 100,
            protein: 3,
            fat: 0,
            carbs: 28,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Grains',
            food: 'Oats, dry',
            servingMetric: '40 g',
            servingUs: '1/2 cup',
            servingGrams: 40,
            protein: 5,
            fat: 3,
            carbs: 27,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Grains',
            food: 'Whole wheat bread',
            servingMetric: '30 g',
            servingUs: '1 slice',
            servingGrams: 30,
            protein: 3,
            fat: 1,
            carbs: 14,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Grains',
            food: 'Quinoa',
            servingMetric: '100 g',
            servingUs: '3/4 cup',
            servingGrams: 100,
            protein: 4,
            fat: 2,
            carbs: 21,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Grains',
            food: 'Rice cakes',
            servingMetric: '12 g',
            servingUs: '1 cake',
            servingGrams: 12,
            protein: 0,
            fat: 0,
            carbs: 10,
          ),
        ],
      ),
      _ShortcutCategory(
        label: 'Snacks',
        items: <ShortcutFoodEntry>[
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Snacks',
            food: 'Granola bar',
            servingMetric: '28 g',
            servingUs: '1 bar',
            servingGrams: 28,
            protein: 2,
            fat: 4,
            carbs: 19,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Snacks',
            food: 'Pretzels',
            servingMetric: '28 g',
            servingUs: '1 oz',
            servingGrams: 28,
            protein: 2,
            fat: 1,
            carbs: 22,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Snacks',
            food: 'Crackers',
            servingMetric: '28 g',
            servingUs: '1 oz',
            servingGrams: 28,
            protein: 2,
            fat: 3,
            carbs: 20,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Snacks',
            food: 'Fruit cup',
            servingMetric: '150 g',
            servingUs: '1 cup',
            servingGrams: 150,
            protein: 1,
            fat: 0,
            carbs: 30,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Snacks',
            food: 'Trail mix',
            servingMetric: '28 g',
            servingUs: '1 oz',
            servingGrams: 28,
            protein: 4,
            fat: 9,
            carbs: 15,
          ),
        ],
      ),
      _ShortcutCategory(
        label: 'Dairy',
        items: <ShortcutFoodEntry>[
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Dairy',
            food: 'Plain 0% Greek yogurt',
            servingMetric: '170 g',
            servingUs: '6 oz',
            servingGrams: 170,
            protein: 17,
            fat: 0,
            carbs: 6,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Dairy',
            food: 'Cottage cheese',
            servingMetric: '100 g',
            servingUs: '3.5 oz',
            servingGrams: 100,
            protein: 11,
            fat: 4,
            carbs: 3,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Dairy',
            food: 'Milk',
            servingMetric: '240 mL',
            servingUs: '1 cup',
            servingGrams: 240,
            protein: 8,
            fat: 8,
            carbs: 12,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Dairy',
            food: 'Skyr',
            servingMetric: '170 g',
            servingUs: '6 oz',
            servingGrams: 170,
            protein: 17,
            fat: 0,
            carbs: 5,
          ),
          ShortcutFoodEntry(
            macro: 'C',
            category: 'Dairy',
            food: 'Yogurt drink',
            servingMetric: '200 g',
            servingUs: '1 bottle',
            servingGrams: 200,
            protein: 7,
            fat: 2,
            carbs: 22,
          ),
        ],
      ),
    ],
  ),
];

class ShortcutPanel extends StatefulWidget {
  const ShortcutPanel({
    super.key,
    this.useMetricServings = true,
    this.onEntryTap,
  });

  final bool useMetricServings;
  final ValueChanged<ShortcutFoodEntry>? onEntryTap;

  @override
  State<ShortcutPanel> createState() => _ShortcutPanelState();
}

class _ShortcutPanelState extends State<ShortcutPanel> {
  final TextEditingController _amountController = TextEditingController(
    text: '100',
  );
  final TextEditingController _searchController = TextEditingController();

  _ShortcutCategory? _selectedCategory;
  ShortcutFoodEntry? _selectedEntry;
  List<ShortcutFoodEntry> _customFoods = <ShortcutFoodEntry>[];

  /// Built-in categories with matching custom foods merged in; any custom
  /// foods left in the default 'Custom' bucket appear as their own category
  /// at the end.
  List<_ShortcutCategory> get _mergedCategories {
    final Map<String, List<ShortcutFoodEntry>> customByCategory =
        <String, List<ShortcutFoodEntry>>{};
    for (final ShortcutFoodEntry food in _customFoods) {
      final String key =
          food.category.trim().isEmpty ? 'Custom' : food.category;
      customByCategory.putIfAbsent(key, () => <ShortcutFoodEntry>[]).add(food);
    }

    final Set<String> matchedKeys = <String>{};
    final List<_ShortcutCategory> merged = <_ShortcutCategory>[];
    for (final _ShortcutMacroGroup group in _shortcutMacroGroups) {
      for (final _ShortcutCategory category in group.categories) {
        final List<ShortcutFoodEntry>? extra = customByCategory[category.label];
        if (extra == null) {
          merged.add(category);
          continue;
        }
        matchedKeys.add(category.label);
        merged.add(
          _ShortcutCategory(
            label: category.label,
            items: <ShortcutFoodEntry>[...category.items, ...extra],
          ),
        );
      }
    }

    for (final MapEntry<String, List<ShortcutFoodEntry>> entry
        in customByCategory.entries) {
      if (!matchedKeys.contains(entry.key)) {
        merged.add(_ShortcutCategory(label: entry.key, items: entry.value));
      }
    }
    return merged;
  }

  @override
  void initState() {
    super.initState();
    _loadCustomFoods();
  }

  Future<void> _loadCustomFoods() async {
    final List<ShortcutFoodEntry> foods = TrackingStorage.instance
        .loadCustomFoodsRaw()
        .map(ShortcutFoodEntry.fromJson)
        .where((ShortcutFoodEntry entry) => entry.food.trim().isNotEmpty)
        .toList(growable: true);
    if (mounted) {
      setState(() => _customFoods = foods);
    }
  }

  Future<void> _saveCustomFoods() {
    return TrackingStorage.instance.saveCustomFoodsRaw(
      _customFoods.map((ShortcutFoodEntry entry) => entry.toJson()).toList(),
    );
  }

  bool _isCustomEntry(ShortcutFoodEntry entry) => _customFoods.contains(entry);

  Future<void> _openCustomFoodEditor({ShortcutFoodEntry? entry}) async {
    final ShortcutFoodEntry? savedEntry = await showDialog<ShortcutFoodEntry>(
      context: context,
      builder: (BuildContext context) => _CustomFoodEditor(
        entry: entry,
        categoryLabels: _allCategoryLabels(),
      ),
    );
    if (savedEntry == null || !mounted) {
      return;
    }

    setState(() {
      if (entry == null) {
        _customFoods = <ShortcutFoodEntry>[..._customFoods, savedEntry];
      } else {
        final int index = _customFoods.indexOf(entry);
        if (index >= 0) {
          _customFoods[index] = savedEntry;
        }
      }
    });
    await _saveCustomFoods();
  }

  String get _searchQuery => _searchController.text.trim().toLowerCase();

  List<_ShortcutCategory> get _visibleCategories {
    return _mergedCategories
        .where(
          (_ShortcutCategory category) =>
              _searchQuery.isEmpty ||
              category.label.toLowerCase().contains(_searchQuery) ||
              category.items.any(
                (ShortcutFoodEntry entry) =>
                    entry.food.toLowerCase().contains(_searchQuery),
              ),
        )
        .toList(growable: false);
  }

  List<ShortcutFoodEntry> get _visibleItems {
    final List<ShortcutFoodEntry> items =
        _selectedCategory?.items ?? const <ShortcutFoodEntry>[];
    if (_searchQuery.isEmpty ||
        (_selectedCategory?.label.toLowerCase().contains(_searchQuery) ??
            false)) {
      return items;
    }
    return items
        .where(
          (ShortcutFoodEntry entry) =>
              entry.food.toLowerCase().contains(_searchQuery),
        )
        .toList(growable: false);
  }

  List<_ShortcutSearchResult> get _searchResults {
    if (_searchQuery.isEmpty) {
      return const <_ShortcutSearchResult>[];
    }

    final List<_ShortcutSearchResult> results = <_ShortcutSearchResult>[
      for (final _ShortcutCategory category in _mergedCategories)
        for (final ShortcutFoodEntry entry in category.items)
          if (entry.food.toLowerCase().contains(_searchQuery) ||
              category.label.toLowerCase().contains(_searchQuery))
            _ShortcutSearchResult(category: category, entry: entry),
    ];

    int matchRank(_ShortcutSearchResult result) {
      final String food = result.entry.food.toLowerCase();
      final String category = result.category.label.toLowerCase();
      if (food.startsWith(_searchQuery)) {
        return 0;
      }
      if (category.startsWith(_searchQuery)) {
        return 1;
      }
      return 2;
    }

    results.sort((a, b) => matchRank(a).compareTo(matchRank(b)));
    return results;
  }

  void _selectCategory(_ShortcutCategory category) {
    setState(() {
      _selectedCategory = category;
      _selectedEntry = null;
      _amountController.text = '100';
    });
  }

  void _selectEntry(ShortcutFoodEntry entry) {
    setState(() {
      _selectedEntry = entry;
      _amountController.text = entry.servingGrams.round().toString();
    });
  }

  void _selectSearchResult(_ShortcutSearchResult result) {
    setState(() {
      _selectedCategory = result.category;
      _selectedEntry = result.entry;
      _amountController.text = result.entry.servingGrams.round().toString();
    });
  }

  void _addSelectedEntry() {
    if (_selectedEntry == null) {
      return;
    }

    final double enteredGrams =
        double.tryParse(_amountController.text) ?? _selectedEntry!.servingGrams;
    final ShortcutFoodEntry scaledEntry = _selectedEntry!.scaled(enteredGrams);
    widget.onEntryTap?.call(scaledEntry);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Widget _selectionRow(String label, {VoidCallback? onBack}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          if (onBack != null)
            InkWell(
              onTap: onBack,
              borderRadius: BorderRadius.circular(8),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: Color(0xFFE7EEF6),
                  size: 18,
                ),
              ),
            ),
          if (onBack != null) const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFFE7EEF6),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color panelAccent = Color(0xFF1C2D3D);
    const Color borderColor = Color(0xFF2C4459);
    const Color textColor = Color(0xFFE7EEF6);
    const Color mutedText = Color(0xFFB3C5D7);
    const Color accent = Color(0xFF2A6C96);

    final Widget content;

    if (_selectedEntry != null) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: panelAccent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.useMetricServings
                      ? _selectedEntry!.servingMetric
                      : _selectedEntry!.servingUs,
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      'Amount',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'g',
                          hintStyle: const TextStyle(color: mutedText),
                          filled: true,
                          fillColor: const Color(0xFF172331),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFF36506A),
                              width: 1,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFF36506A),
                              width: 1,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFF6AA8D4),
                              width: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'g',
                      style: TextStyle(
                        color: mutedText,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF172331),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Est. macros',
                  style: TextStyle(
                    color: mutedText,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${_selectedEntry!.protein.toStringAsFixed(0)}P / ${_selectedEntry!.fat.toStringAsFixed(0)}F / ${_selectedEntry!.carbs.toStringAsFixed(0)}C',
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_isCustomEntry(_selectedEntry!))
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _openCustomFoodEditor(entry: _selectedEntry),
                icon: const Icon(Icons.edit_rounded, size: 16),
                label: const Text('Edit item'),
                style: TextButton.styleFrom(foregroundColor: mutedText),
              ),
            ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _addSelectedEntry,
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Add',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          _selectionRow(
            _selectedEntry!.food.toLowerCase(),
          ),
          const SizedBox(height: 6),
          _selectionRow(
            _selectedCategory!.label.toLowerCase(),
            onBack: () {
              setState(() {
                _selectedEntry = null;
                _amountController.text = '100';
              });
            },
          ),
        ],
      );
    } else if (_selectedCategory != null) {
      final bool showAddItem = _searchQuery.isNotEmpty && _visibleItems.isEmpty;
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: showAddItem
                ? Align(
                    alignment: Alignment.bottomCenter,
                    child: SizedBox(
                      width: MediaQuery.sizeOf(context).width * 0.6,
                      child: InkWell(
                        onTap: () => _openCustomFoodEditor(),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: borderColor),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'add item +',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: _visibleItems.length,
                    separatorBuilder: (_, __) =>
                        const Divider(color: borderColor, height: 1),
                    itemBuilder: (BuildContext context, int index) {
                      final ShortcutFoodEntry entry = _visibleItems[index];
                      final String servingLabel = widget.useMetricServings
                          ? entry.servingMetric
                          : entry.servingUs;

                      return InkWell(
                        onTap: () => _selectEntry(entry),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  entry.food.toLowerCase(),
                                  style: const TextStyle(
                                    color: textColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                servingLabel,
                                style: const TextStyle(
                                  color: mutedText,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 6),
          _selectionRow(
            _selectedCategory!.label.toLowerCase(),
            onBack: () {
              setState(() {
                _selectedCategory = null;
              });
            },
          ),
        ],
      );
    } else {
      final bool showTopLevelAddItem =
          _searchQuery.isNotEmpty && _searchResults.isEmpty;
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: showTopLevelAddItem
                ? Align(
                    alignment: Alignment.bottomCenter,
                    child: SizedBox(
                      width: MediaQuery.sizeOf(context).width * 0.6,
                      child: InkWell(
                        onTap: () => _openCustomFoodEditor(),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: borderColor),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'add item +',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: _searchQuery.isEmpty
                        ? _visibleCategories.length
                        : _searchResults.length + 1,
                    separatorBuilder: (_, __) =>
                        const Divider(color: borderColor, height: 1),
                    itemBuilder: (BuildContext context, int index) {
                      if (_searchQuery.isNotEmpty) {
                        if (index == _searchResults.length) {
                          return Center(
                            child: SizedBox(
                              width: MediaQuery.sizeOf(context).width * 0.6,
                              child: InkWell(
                                onTap: () => _openCustomFoodEditor(),
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: borderColor),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'add item +',
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }

                        final _ShortcutSearchResult result =
                            _searchResults[index];
                        return InkWell(
                          onTap: () => _selectSearchResult(result),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 12,
                            ),
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: result.category.label.toLowerCase(),
                                    style: const TextStyle(
                                      color: mutedText,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: ' > ',
                                    style: TextStyle(
                                      color: mutedText,
                                      fontSize: 12,
                                    ),
                                  ),
                                  TextSpan(
                                    text: result.entry.food.toLowerCase(),
                                    style: const TextStyle(
                                      color: textColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }

                      final _ShortcutCategory category =
                          _visibleCategories[index];
                      return InkWell(
                        onTap: () => _selectCategory(category),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                          child: Text(
                            category.label.toLowerCase(),
                            style: const TextStyle(
                              color: textColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: content,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 48,
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              hintText: 'search foods or categories',
              hintStyle: const TextStyle(color: mutedText, fontSize: 13),
              prefixIcon: const Icon(Icons.search_rounded, color: mutedText),
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close_rounded),
                      color: mutedText,
                      tooltip: 'Clear search',
                    ),
              filled: true,
              fillColor: const Color(0xFF172331),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF6AA8D4)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CustomFoodEditor extends StatefulWidget {
  const _CustomFoodEditor({required this.categoryLabels, this.entry});

  final ShortcutFoodEntry? entry;
  final List<String> categoryLabels;

  @override
  State<_CustomFoodEditor> createState() => _CustomFoodEditorState();
}

class _CustomFoodEditorState extends State<_CustomFoodEditor> {
  late final TextEditingController _nameController;
  late final TextEditingController _servingController;
  late final TextEditingController _proteinController;
  late final TextEditingController _fatController;
  late final TextEditingController _carbsController;
  late String _selectedCategory;

  @override
  void initState() {
    super.initState();
    final ShortcutFoodEntry? entry = widget.entry;
    _nameController = TextEditingController(text: entry?.food ?? '');
    _servingController = TextEditingController(
      text: entry?.servingGrams.toStringAsFixed(0) ?? '100',
    );
    _proteinController = TextEditingController(
      text: entry?.protein.toStringAsFixed(0) ?? '0',
    );
    _fatController = TextEditingController(
      text: entry?.fat.toStringAsFixed(0) ?? '0',
    );
    _carbsController = TextEditingController(
      text: entry?.carbs.toStringAsFixed(0) ?? '0',
    );
    _selectedCategory = widget.categoryLabels.contains(entry?.category)
        ? entry!.category
        : 'Custom';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _servingController.dispose();
    _proteinController.dispose();
    _fatController.dispose();
    _carbsController.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }

    final double serving = double.tryParse(_servingController.text) ?? 100;
    final double safeServing = serving <= 0 ? 100 : serving;
    double value(TextEditingController controller) =>
        double.tryParse(controller.text) ?? 0;

    Navigator.of(context).pop(
      ShortcutFoodEntry(
        macro: '',
        category: _selectedCategory,
        food: name,
        servingMetric: '${safeServing.toStringAsFixed(0)} g',
        servingUs: '${safeServing.toStringAsFixed(0)} g',
        servingGrams: safeServing,
        protein: value(_proteinController),
        fat: value(_fatController),
        carbs: value(_carbsController),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    const InputDecoration decoration = InputDecoration(
      isDense: true,
      border: OutlineInputBorder(),
    );

    return AlertDialog(
      title: Text(widget.entry == null ? 'add item' : 'edit item'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              autofocus: widget.entry == null,
              decoration: decoration.copyWith(labelText: 'name'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              isExpanded: true,
              decoration: decoration.copyWith(labelText: 'category'),
              items: [
                for (final String label in widget.categoryLabels)
                  DropdownMenuItem<String>(
                    value: label,
                    child: Text(label.toLowerCase()),
                  ),
              ],
              onChanged: (String? value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _servingController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: decoration.copyWith(labelText: 'serving size (g)'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _proteinController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: decoration.copyWith(labelText: 'P'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _fatController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: decoration.copyWith(labelText: 'F'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _carbsController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: decoration.copyWith(labelText: 'C'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('cancel'),
        ),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(backgroundColor: colors.primary),
          child: const Text('save'),
        ),
      ],
    );
  }
}
