import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:recipe_organizer/features/home/model/nutrition_info.dart';
import 'package:recipe_organizer/l10n/l10n.dart';

/// Widget displaying nutrition information for a recipe.
class NutritionSection extends StatelessWidget {
  /// Creates a new [NutritionSection] instance.
  const NutritionSection({
    required this.nutrition,
    super.key,
  });

  /// The nutrition info to display.
  final NutritionInfo? nutrition;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = context.l10n;

    if (nutrition == null || !nutrition!.hasData) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.no_food_outlined,
                size: 48,
                color: theme.colors.mutedForeground,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.noNutritionData,
                style: theme.typography.base.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.nutritionInfo,
            style: theme.typography.lg.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colors.foreground,
            ),
          ),
          const SizedBox(height: 16),
          _buildNutritionCard(theme, l10n),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildNutritionCard(FThemeData theme, AppLocalizations l10n) {
    final items = <_NutritionItem>[];

    if (nutrition!.calories != null) {
      items.add(_NutritionItem(l10n.calories, nutrition!.calories!));
    }
    if (nutrition!.proteinContent != null) {
      items.add(_NutritionItem(l10n.protein, nutrition!.proteinContent!));
    }
    if (nutrition!.carbohydrateContent != null) {
      items.add(_NutritionItem(l10n.carbs, nutrition!.carbohydrateContent!));
    }
    if (nutrition!.fatContent != null) {
      items.add(_NutritionItem(l10n.fat, nutrition!.fatContent!));
    }
    if (nutrition!.fiberContent != null) {
      items.add(_NutritionItem(l10n.fiber, nutrition!.fiberContent!));
    }
    if (nutrition!.sugarContent != null) {
      items.add(_NutritionItem(l10n.sugar, nutrition!.sugarContent!));
    }
    if (nutrition!.sodiumContent != null) {
      items.add(_NutritionItem(l10n.sodium, nutrition!.sodiumContent!));
    }
    if (nutrition!.cholesterolContent != null) {
      items.add(_NutritionItem(l10n.cholesterol, nutrition!.cholesterolContent!));
    }

    return Container(
      decoration: BoxDecoration(
        color: theme.colors.secondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: items
            .asMap()
            .entries
            .map(
              (entry) => _buildNutritionRow(
                theme,
                entry.value.label,
                entry.value.value,
                isLast: entry.key == items.length - 1,
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildNutritionRow(
    FThemeData theme,
    String label,
    String value, {
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: theme.colors.border,
                  width: 0.5,
                ),
              ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.typography.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          Text(
            value,
            style: theme.typography.sm.copyWith(
              fontWeight: FontWeight.w500,
              color: theme.colors.foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class _NutritionItem {
  const _NutritionItem(this.label, this.value);
  final String label;
  final String value;
}
