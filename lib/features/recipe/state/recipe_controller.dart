import 'package:recipe_organizer/features/home/home.dart';
import 'package:signals/signals_flutter.dart';

/// Controller for recipe page state management.
class RecipeController {
  /// Creates a new [RecipeController] instance.
  RecipeController({required Recipe recipe}) {
    _recipe = signal<Recipe>(recipe);
    _baseServings = signal<int?>(_parseServings(recipe.servings));
    _targetServings = signal<int?>(
      baseServings.value != null && baseServings.value! > 0 ? baseServings.value! : null,
    );
  }

  late final Signal<Recipe> _recipe;
  ReadonlySignal<Recipe> get recipe => _recipe;
  late final Signal<int?> _baseServings;
  ReadonlySignal<int?> get baseServings => _baseServings;
  late final Signal<int?> _targetServings;

  /// The target number of servings selected by the user.
  int? get targetServings => _targetServings.value;

  /// Whether scaling is available (recipe has valid serving info).
  bool get canScale => baseServings.value != null && baseServings.value! > 0;

  /// The scale factor based on target vs base servings.
  double get scaleFactor {
    if (!canScale || _targetServings.value == null) return 1;
    return _targetServings.value! / _baseServings.value!;
  }

  /// Whether the recipe has nutrition information.
  bool get hasNutrition => recipe.value.nutrition != null && recipe.value.nutrition!.hasData;

  /// Updates the target servings.
  void setTargetServings(int servings) {
    if (servings > 0) {
      _targetServings.value = servings;
    }
  }

  /// Increments target servings by 1.
  void incrementServings() {
    final current = _targetServings.value ?? _baseServings.value ?? 1;
    _targetServings.value = current + 1;
  }

  /// Decrements target servings by 1 (minimum 1).
  void decrementServings() {
    final current = _targetServings.value ?? _baseServings.value ?? 2;
    if (current > 1) {
      _targetServings.value = current - 1;
    }
  }

  /// Scales an ingredient string by the current scale factor.
  /// Attempts to find and scale numeric quantities at the start.
  String scaleIngredient(String ingredient) {
    if (scaleFactor == 1.0) return ingredient;

    // Match numbers at the beginning (including fractions like 1/2)
    final trimmed = ingredient.trim();
    final regex = RegExp(r'^([\d./]+)\s*');
    final match = regex.firstMatch(trimmed);

    if (match == null) return ingredient;

    final quantityStr = match.group(1)!;
    final rest = trimmed.substring(match.end);

    final quantity = _parseQuantity(quantityStr);
    if (quantity == null) return ingredient;

    final scaled = quantity * scaleFactor;
    final formatted = _formatQuantity(scaled);

    return '$formatted $rest'.trim();
  }

  double? _parseQuantity(String str) {
    // Handle fractions like "1/2"
    if (str.contains('/')) {
      final parts = str.split('/');
      if (parts.length == 2) {
        final num = double.tryParse(parts[0]);
        final den = double.tryParse(parts[1]);
        if (num != null && den != null && den != 0) {
          return num / den;
        }
      }
      return null;
    }
    return double.tryParse(str);
  }

  String _formatQuantity(double value) {
    // Round to 2 decimal places and remove trailing zeros
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    final formatted = value.toStringAsFixed(2);
    return formatted.replaceAll(RegExp(r'\.?0+$'), '');
  }

  int? _parseServings(String? servings) {
    if (servings == null) return null;
    final match = RegExp(r'\d+').firstMatch(servings);
    if (match == null) return null;
    return int.tryParse(match.group(0)!);
  }
}
