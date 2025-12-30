import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:recipe_organizer/features/home/model/recipe.dart';
import 'package:recipe_organizer/features/recipe/state/recipe_controller.dart';
import 'package:recipe_organizer/features/recipe/view/widgets/ingredients_section.dart';
import 'package:recipe_organizer/features/recipe/view/widgets/instructions_section.dart';
import 'package:recipe_organizer/features/recipe/view/widgets/nutrition_section.dart';
import 'package:recipe_organizer/features/recipe/view/widgets/recipe_overview_tab.dart';
import 'package:recipe_organizer/features/recipe/view/widgets/serving_scaler.dart';
import 'package:recipe_organizer/l10n/l10n.dart';
import 'package:signals/signals_flutter.dart';

/// Page for displaying a recipe with tabbed navigation.
class RecipePage extends StatefulWidget {
  /// Creates a new [RecipePage] instance.
  const RecipePage({
    required this.recipe,
    required this.onDelete,
    this.onCancel,
    this.onEdit,
    this.isProcessing = false,
    super.key,
  });

  /// The recipe to display.
  final Recipe recipe;

  /// Callback when delete is pressed.
  final VoidCallback onDelete;

  /// Callback when cancel/back is pressed.
  final VoidCallback? onCancel;

  /// Callback when edit is pressed.
  final VoidCallback? onEdit;

  /// Whether an action is in progress.
  final bool isProcessing;

  @override
  State<RecipePage> createState() => _RecipePageState();
}

class _RecipePageState extends State<RecipePage> {
  late final RecipeController _controller;
  late final PageController _pageController;
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = RecipeController(recipe: widget.recipe);
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _onTabTapped(int index) async {
    setState(() => _selectedTabIndex = index);
    await _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    setState(() => _selectedTabIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = context.l10n;

    final tabs = [
      l10n.tabOverview,
      l10n.ingredients,
      l10n.instructions,
      if (_controller.hasNutrition) l10n.tabNutrition,
    ];

    return FScaffold(
      header: const FHeader(
      ),
      footer: _buildBottomBar(theme, l10n),
      child: Column(
        children: [
          _buildTabBar(theme, tabs),
          Expanded(
            child: _buildTabContent(theme, l10n),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(FThemeData theme, List<String> tabs) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colors.border),
        ),
      ),
      child: Row(
        children: tabs.asMap().entries.map((entry) {
          final index = entry.key;
          final label = entry.value;
          final isSelected = index == _selectedTabIndex;

          return Expanded(
            child: GestureDetector(
              onTap: () => _onTabTapped(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected ? theme.colors.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: theme.typography.xs.copyWith(
                    color: isSelected ? theme.colors.primary : theme.colors.mutedForeground,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTabContent(FThemeData theme, AppLocalizations l10n) {
    return PageView(
      controller: _pageController,
      onPageChanged: _onPageChanged,
      children: [
        RecipeOverviewTab(recipe: widget.recipe),
        _buildIngredientsTab(theme, l10n),
        _buildInstructionsTab(),
        if (_controller.hasNutrition)
          NutritionSection(nutrition: widget.recipe.nutrition),
      ],
    );
  }

  Widget _buildIngredientsTab(FThemeData theme, AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_controller.canScale) ...[
            Watch(
              (_) => ServingScaler(
                currentServings: _controller.targetServings ?? 1,
                originalServings: _controller.baseServings.value,
                onIncrement: _controller.incrementServings,
                onDecrement: _controller.decrementServings,
              ),
            ),
            const SizedBox(height: 16),
          ],
          Watch(
            (_) => IngredientsSection(
              ingredients: widget.recipe.ingredients.map(_controller.scaleIngredient).toList(),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildInstructionsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InstructionsSection(instructions: widget.recipe.instructions),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildBottomBar(FThemeData theme, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colors.background,
        border: Border(
          top: BorderSide(color: theme.colors.border),
        ),
      ),
      child: SafeArea(
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: FButton(
                onPress: widget.isProcessing ? null : widget.onEdit,
                child: Text(l10n.editRecipe),
              ),
            ),
            FButton(
              style: FButtonStyle.destructive(),
              onPress: widget.isProcessing ? null : _confirmDelete,
              child: widget.isProcessing ? const FCircularProgress() : const Icon(FIcons.trash),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final l10n = context.l10n;
    final confirmed = await showFDialog<bool>(
      context: context,
      builder: (context, style, animation) => FDialog(
        title: Text(l10n.deleteRecipeConfirmTitle),
        body: Text(l10n.deleteRecipeConfirmMessage),
        actions: [
          FButton(
            style: FButtonStyle.outline(),
            onPress: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FButton(
            style: FButtonStyle.destructive(),
            onPress: () => Navigator.of(context).pop(true),
            child: Text(l10n.deleteRecipe),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      widget.onDelete();
    }
  }
}
