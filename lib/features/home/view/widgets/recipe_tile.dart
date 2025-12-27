import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:recipe_organizer/features/home/model/recipe.dart';
import 'package:recipe_organizer/features/home/view/widgets/loading_shimmer.dart';

/// A tile widget displaying a recipe in a list format.
/// Shows image on the left, name/description in the middle, and time on the right.
class RecipeTile extends StatelessWidget {
  /// Creates a new [RecipeTile] instance.
  const RecipeTile({
    required this.recipe,
    this.onTap,
    super.key,
  });

  /// The recipe to display.
  final Recipe recipe;

  /// Callback when the tile is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return FTile.raw(
      style: (style) => style.copyWith(
        margin: const EdgeInsets.only(bottom: 4),
      ),
      onPress: onTap,
      child: Row(
        children: [
          Expanded(
            child: _buildImage(theme),
          ),
          const SizedBox(width: 12),
          // Title/Description: 1/4 of the tile
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  recipe.name,
                  style: theme.typography.base.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (recipe.description != null && recipe.description!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    recipe.description!,
                    style: theme.typography.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Time info: 1/4 of the tile
        ],
      ),
    );
  }

  Widget _buildImage(FThemeData theme) {
    final imageUrl = recipe.imageUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: AspectRatio(
        aspectRatio: 1,
        child: imageUrl != null && imageUrl.isNotEmpty
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _buildPlaceholder(theme),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return _buildLoadingPlaceholder(theme);
                },
              )
            : _buildPlaceholder(theme),
      ),
    );
  }

  Widget _buildPlaceholder(FThemeData theme) {
    return ColoredBox(
      color: theme.colors.secondary,
      child: Center(
        child: Icon(
          Icons.restaurant,
          size: 24,
          color: theme.colors.secondaryForeground,
        ),
      ),
    );
  }

  Widget _buildLoadingPlaceholder(FThemeData theme) {
    return const LoadingShimmer(width: 56, height: 56);
  }
}
