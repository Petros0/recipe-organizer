import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:recipe_organizer/features/home/model/recipe.dart';
import 'package:recipe_organizer/features/recipe/view/widgets/recipe_metadata_row.dart';
import 'package:recipe_organizer/features/recipe/view/widgets/source_attribution.dart';

/// Overview tab displaying recipe image, description, and metadata.
class RecipeOverviewTab extends StatelessWidget {
  /// Creates a new [RecipeOverviewTab] instance.
  const RecipeOverviewTab({
    required this.recipe,
    super.key,
  });

  /// The recipe to display.
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImage(theme),
          Text(
            recipe.name,
            style: theme.typography.lg.copyWith(fontWeight: FontWeight.w600),
          ),
          if (recipe.description != null) ...[
            const SizedBox(height: 16),
            _buildDescription(theme),
          ],
          const SizedBox(height: 16),
          RecipeMetadataRow(
            prepTime: recipe.prepTime,
            cookTime: recipe.cookTime,
            totalTime: recipe.totalTime,
            servings: recipe.servings,
          ),
          const SizedBox(height: 16),
          _buildChips(theme),
          if (recipe.sourceUrl != null || recipe.authorName != null) ...[
            const SizedBox(height: 24),
            SourceAttribution(
              sourceUrl: recipe.sourceUrl,
              authorName: recipe.authorName,
              authorUrl: recipe.authorUrl,
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildImage(FThemeData theme) {
    final imageUrl = recipe.imageUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: imageUrl != null
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _buildPlaceholderImage(theme),
              )
            : _buildPlaceholderImage(theme),
      ),
    );
  }

  Widget _buildPlaceholderImage(FThemeData theme) {
    return ColoredBox(
      color: theme.colors.secondary,
      child: Center(
        child: Icon(
          Icons.restaurant,
          size: 48,
          color: theme.colors.secondaryForeground,
        ),
      ),
    );
  }

  Widget _buildDescription(FThemeData theme) {
    return Text(
      recipe.description!,
      style: theme.typography.base.copyWith(
        color: theme.colors.mutedForeground,
        height: 1.5,
      ),
    );
  }

  Widget _buildChips(FThemeData theme) {
    final chips = <Widget>[];

    // Categories
    if (recipe.recipeCategory != null) {
      for (final category in recipe.recipeCategory!) {
        chips.add(_buildBadge(theme, category, theme.colors.primary));
      }
    }

    // Cuisines
    if (recipe.recipeCuisine != null) {
      for (final cuisine in recipe.recipeCuisine!) {
        chips.add(_buildBadge(theme, cuisine, theme.colors.secondary));
      }
    }

    // Keywords
    if (recipe.keywords != null && recipe.keywords!.isNotEmpty) {
      final keywords = recipe.keywords!.split(',').map((k) => k.trim()).where((k) => k.isNotEmpty);
      for (final keyword in keywords.take(5)) {
        chips.add(_buildBadge(theme, keyword, theme.colors.muted));
      }
    }

    if (chips.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: chips,
    );
  }

  Widget _buildBadge(FThemeData theme, String label, Color backgroundColor) {
    return FBadge(
      style: FBadgeStyle.secondary(),
      child: Text(label),
    );
  }
}
