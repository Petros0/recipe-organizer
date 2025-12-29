import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_organizer/features/home/model/recipe.dart';
import 'package:recipe_organizer/features/recipe/state/recipe_controller.dart';

Recipe _createRecipe({String? servings}) {
  return Recipe(
    id: 'test-id',
    name: 'Test Recipe',
    recipeYield: servings != null ? [servings] : null,
  );
}

void main() {
  group('RecipeController', () {
    group('initialization', () {
      test('initializes with base servings', () {
        final recipe = _createRecipe(servings: '4');
        final controller = RecipeController(recipe: recipe);

        expect(controller.canScale, isTrue);
        expect(controller.targetServings, equals(4));
        expect(controller.scaleFactor, equals(1.0));
      });

      test('initializes without servings', () {
        final recipe = _createRecipe();
        final controller = RecipeController(recipe: recipe);

        expect(controller.canScale, isFalse);
        expect(controller.targetServings, isNull);
        expect(controller.scaleFactor, equals(1.0));
      });

      test('initializes with zero servings as not scalable', () {
        final recipe = _createRecipe(servings: '0');
        final controller = RecipeController(recipe: recipe);

        expect(controller.canScale, isFalse);
      });
    });

    group('scaling', () {
      test('incrementServings increases target', () {
        final recipe = _createRecipe(servings: '4');
        final controller = RecipeController(recipe: recipe);

        controller.incrementServings();

        expect(controller.targetServings, equals(5));
        expect(controller.scaleFactor, equals(1.25));
      });

      test('decrementServings decreases target', () {
        final recipe = _createRecipe(servings: '4');
        final controller = RecipeController(recipe: recipe);

        controller.decrementServings();

        expect(controller.targetServings, equals(3));
        expect(controller.scaleFactor, equals(0.75));
      });

      test('decrementServings stops at 1', () {
        final recipe = _createRecipe(servings: '2');
        final controller = RecipeController(recipe: recipe);

        controller.decrementServings();
        controller.decrementServings();

        expect(controller.targetServings, equals(1));
      });

      test('setTargetServings updates target', () {
        final recipe = _createRecipe(servings: '4');
        final controller = RecipeController(recipe: recipe);

        controller.setTargetServings(8);

        expect(controller.targetServings, equals(8));
        expect(controller.scaleFactor, equals(2.0));
      });

      test('setTargetServings ignores zero or negative', () {
        final recipe = _createRecipe(servings: '4');
        final controller = RecipeController(recipe: recipe);

        controller.setTargetServings(0);
        expect(controller.targetServings, equals(4));

        controller.setTargetServings(-1);
        expect(controller.targetServings, equals(4));
      });
    });

    group('scaleIngredient', () {
      test('scales simple numeric ingredients', () {
        final recipe = _createRecipe(servings: '4');
        final controller = RecipeController(recipe: recipe);
        controller.setTargetServings(8);

        final actual = controller.scaleIngredient('2 cups flour');

        expect(actual, equals('4 cups flour'));
      });

      test('scales decimal ingredients', () {
        final recipe = _createRecipe(servings: '4');
        final controller = RecipeController(recipe: recipe);
        controller.setTargetServings(8);

        final actual = controller.scaleIngredient('1.5 cups sugar');

        expect(actual, equals('3 cups sugar'));
      });

      test('scales fractional ingredients', () {
        final recipe = _createRecipe(servings: '4');
        final controller = RecipeController(recipe: recipe);
        controller.setTargetServings(8);

        final actual = controller.scaleIngredient('1/2 cup milk');

        expect(actual, equals('1 cup milk'));
      });

      test('does not scale when factor is 1', () {
        final recipe = _createRecipe(servings: '4');
        final controller = RecipeController(recipe: recipe);

        final actual = controller.scaleIngredient('2 cups flour');

        expect(actual, equals('2 cups flour'));
      });

      test('preserves non-numeric ingredients', () {
        final recipe = _createRecipe(servings: '4');
        final controller = RecipeController(recipe: recipe);
        controller.setTargetServings(8);

        final actual = controller.scaleIngredient('salt to taste');

        expect(actual, equals('salt to taste'));
      });

      test('handles ingredients with leading whitespace', () {
        final recipe = _createRecipe(servings: '4');
        final controller = RecipeController(recipe: recipe);
        controller.setTargetServings(8);

        final actual = controller.scaleIngredient('  2 cups flour');

        expect(actual, equals('4 cups flour'));
      });
    });
  });
}
