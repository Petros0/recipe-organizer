import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:recipe_organizer/features/home/model/recipe.dart';
import 'package:recipe_organizer/features/recipe/view/recipe_page.dart';

import '../../../helpers/helpers.dart';

void main() {
  const testRecipe = Recipe(
    id: 'test-id',
    name: 'Test Recipe',
    description: 'A test recipe',
    ingredients: ['1 cup flour', '2 eggs'],
    instructions: ['Mix ingredients', 'Bake at 350F'],
  );

  group('RecipePage swipe navigation', () {
    testWidgets('renders tab bar with tabs', (tester) async {
      await tester.pumpApp(
        FTheme(
          data: FThemes.zinc.light,
          child: RecipePage(
            recipe: testRecipe,
            onDelete: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Ingredients'), findsOneWidget);
      expect(find.text('Instructions'), findsOneWidget);
    });

    testWidgets('swipe left navigates to next tab', (tester) async {
      await tester.pumpApp(
        FTheme(
          data: FThemes.zinc.light,
          child: RecipePage(
            recipe: testRecipe,
            onDelete: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find PageView and swipe left
      final pageView = find.byType(PageView);
      expect(pageView, findsOneWidget);

      await tester.drag(pageView, const Offset(-400, 0));
      await tester.pumpAndSettle();

      // Should now show ingredients tab content
      expect(find.text('1 cup flour'), findsOneWidget);
    });

    testWidgets('swipe right navigates to previous tab', (tester) async {
      await tester.pumpApp(
        FTheme(
          data: FThemes.zinc.light,
          child: RecipePage(
            recipe: testRecipe,
            onDelete: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Swipe left twice to get to Instructions
      final pageView = find.byType(PageView);
      await tester.drag(pageView, const Offset(-400, 0));
      await tester.pumpAndSettle();
      await tester.drag(pageView, const Offset(-400, 0));
      await tester.pumpAndSettle();

      // Should show instructions
      expect(find.text('Mix ingredients'), findsOneWidget);

      // Swipe right to go back
      await tester.drag(pageView, const Offset(400, 0));
      await tester.pumpAndSettle();

      // Should show ingredients again
      expect(find.text('1 cup flour'), findsOneWidget);
    });

    testWidgets('tapping tab navigates to that tab', (tester) async {
      await tester.pumpApp(
        FTheme(
          data: FThemes.zinc.light,
          child: RecipePage(
            recipe: testRecipe,
            onDelete: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap on Instructions tab
      await tester.tap(find.text('Instructions'));
      await tester.pumpAndSettle();

      // Should show instructions content
      expect(find.text('Mix ingredients'), findsOneWidget);
    });
  });
}
