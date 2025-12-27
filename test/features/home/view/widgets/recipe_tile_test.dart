import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:recipe_organizer/features/home/model/recipe.dart';
import 'package:recipe_organizer/features/home/view/widgets/recipe_tile.dart';

void main() {
  group('RecipeTile', () {
    Widget buildTestWidget({
      required Recipe recipe,
      VoidCallback? onTap,
    }) {
      return MaterialApp(
        home: FTheme(
          data: FThemes.zinc.dark,
          child: Scaffold(
            body: ListView(
              children: [
                RecipeTile(
                  recipe: recipe,
                  onTap: onTap,
                ),
              ],
            ),
          ),
        ),
      );
    }

    testWidgets('displays recipe name', (tester) async {
      // Arrange
      const recipe = Recipe(
        id: 'test-id',
        name: 'Chocolate Cake',
      );

      // Act
      await tester.pumpWidget(buildTestWidget(recipe: recipe));
      await tester.pump();

      // Assert
      expect(find.text('Chocolate Cake'), findsOneWidget);
    });

    testWidgets('displays recipe description when provided', (tester) async {
      // Arrange
      const recipe = Recipe(
        id: 'test-id',
        name: 'Chocolate Cake',
        description: 'A delicious chocolate cake recipe',
      );

      // Act
      await tester.pumpWidget(buildTestWidget(recipe: recipe));
      await tester.pump();

      // Assert
      expect(find.text('A delicious chocolate cake recipe'), findsOneWidget);
    });

    testWidgets('does not display description when null', (tester) async {
      // Arrange
      const recipe = Recipe(
        id: 'test-id',
        name: 'Chocolate Cake',
      );

      // Act
      await tester.pumpWidget(buildTestWidget(recipe: recipe));
      await tester.pump();

      // Assert
      // Name should be found, description text should not exist
      expect(find.text('Chocolate Cake'), findsOneWidget);
      // Verify no description was rendered by checking it doesn't exist
      expect(find.textContaining('description'), findsNothing);
    });

    testWidgets('does not display description when empty', (tester) async {
      // Arrange
      const recipe = Recipe(
        id: 'test-id',
        name: 'Chocolate Cake',
        description: '',
      );

      // Act
      await tester.pumpWidget(buildTestWidget(recipe: recipe));
      await tester.pump();

      // Assert
      expect(find.text('Chocolate Cake'), findsOneWidget);
      // Empty string description should not be rendered
      expect(find.text(''), findsNothing);
    });

    testWidgets('shows placeholder icon when no image URL', (tester) async {
      // Arrange
      const recipe = Recipe(
        id: 'test-id',
        name: 'Chocolate Cake',
      );

      // Act
      await tester.pumpWidget(buildTestWidget(recipe: recipe));
      await tester.pump();

      // Assert
      expect(find.byIcon(Icons.restaurant), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      // Arrange
      var tapped = false;
      const recipe = Recipe(
        id: 'test-id',
        name: 'Chocolate Cake',
      );

      // Act
      await tester.pumpWidget(
        buildTestWidget(
          recipe: recipe,
          onTap: () => tapped = true,
        ),
      );
      await tester.pump();
      await tester.tap(find.byType(RecipeTile));
      // Pump with duration to allow ForUI tap animation timer to complete
      await tester.pump(const Duration(milliseconds: 100));

      // Assert
      expect(tapped, isTrue);
    });

    testWidgets('uses Row layout with Expanded children', (tester) async {
      // Arrange
      const recipe = Recipe(
        id: 'test-id',
        name: 'Chocolate Cake',
        description: 'A delicious recipe',
      );

      // Act
      await tester.pumpWidget(buildTestWidget(recipe: recipe));
      await tester.pump();

      // Assert - verify the Row and Expanded layout exists
      expect(find.byType(Row), findsWidgets);
      expect(find.byType(Expanded), findsWidgets);
    });
  });
}
