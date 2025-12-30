import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:recipe_organizer/features/home/model/recipe_request.dart';
import 'package:recipe_organizer/features/home/state/pending_import.dart';
import 'package:recipe_organizer/features/home/view/widgets/pending_import_tile.dart';
import 'package:recipe_organizer/l10n/l10n.dart';

void main() {
  group('PendingImportTile', () {
    Widget buildTestWidget({
      required PendingImport pendingImport,
      VoidCallback? onRetry,
      VoidCallback? onDismiss,
    }) {
      return MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: FTheme(
          data: FThemes.zinc.dark,
          child: Scaffold(
            body: ListView(
              children: [
                PendingImportTile(
                  pendingImport: pendingImport,
                  onRetry: onRetry,
                  onDismiss: onDismiss,
                ),
              ],
            ),
          ),
        ),
      );
    }

    PendingImport createPendingImport({String? errorMessage, bool isSubscribed = false}) {
      return PendingImport(
        request: RecipeRequest(
          id: 'test-id',
          url: 'https://example.com/recipe',
          status: RecipeRequestStatus.requested,
          userId: 'user-123',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        userId: 'user-123',
        errorMessage: errorMessage,
        isSubscribed: isSubscribed,
      );
    }

    testWidgets('shows loading state when import is in progress', (tester) async {
      // Arrange
      final pendingImport = createPendingImport();

      // Act
      await tester.pumpWidget(buildTestWidget(pendingImport: pendingImport));
      await tester.pump();

      // Assert - loading state shows CircularProgressIndicator
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsNothing);
    });

    testWidgets('shows connecting text when subscribing', (tester) async {
      // Arrange
      final pendingImport = createPendingImport();

      // Act
      await tester.pumpWidget(buildTestWidget(pendingImport: pendingImport));
      await tester.pump();

      // Assert - shows connecting when not yet subscribed
      expect(find.text('Connecting...'), findsOneWidget);
    });

    testWidgets('shows extracting text when subscribed', (tester) async {
      // Arrange
      final pendingImport = createPendingImport(isSubscribed: true);

      // Act
      await tester.pumpWidget(buildTestWidget(pendingImport: pendingImport));
      await tester.pump();

      // Assert - shows extracting when subscribed
      expect(find.text('Extracting recipe...'), findsOneWidget);
    });

    testWidgets('shows error icon when import has error', (tester) async {
      // Arrange
      final pendingImport = createPendingImport(
        errorMessage: 'Failed to extract recipe',
      );

      // Act
      await tester.pumpWidget(buildTestWidget(pendingImport: pendingImport));
      await tester.pump();

      // Assert
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows error message when import failed', (tester) async {
      // Arrange
      final pendingImport = createPendingImport(
        errorMessage: 'Failed to extract recipe',
      );

      // Act
      await tester.pumpWidget(buildTestWidget(pendingImport: pendingImport));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Failed to extract recipe'), findsOneWidget);
    });

    testWidgets('shows Import failed title in error state', (tester) async {
      // Arrange
      final pendingImport = createPendingImport(
        errorMessage: 'Some error',
      );

      // Act
      await tester.pumpWidget(buildTestWidget(pendingImport: pendingImport));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Import failed'), findsOneWidget);
    });

    testWidgets('shows popup menu in error state', (tester) async {
      // Arrange
      final pendingImport = createPendingImport(
        errorMessage: 'Import failed',
      );

      // Act
      await tester.pumpWidget(
        buildTestWidget(
          pendingImport: pendingImport,
          onRetry: () {},
          onDismiss: () {},
        ),
      );
      await tester.pump();

      // Assert - popup menu button should be present
      expect(find.byIcon(Icons.more_vert), findsOneWidget);
    });

    testWidgets('calls onRetry when retry menu item is pressed', (tester) async {
      // Arrange
      var retryPressed = false;
      final pendingImport = createPendingImport(
        errorMessage: 'Import failed',
      );

      // Act
      await tester.pumpWidget(
        buildTestWidget(
          pendingImport: pendingImport,
          onRetry: () => retryPressed = true,
        ),
      );
      await tester.pumpAndSettle();

      // Open popup menu
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();

      // Tap retry
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      // Assert
      expect(retryPressed, isTrue);
    });

    testWidgets('calls onDismiss when dismiss menu item is pressed', (tester) async {
      // Arrange
      var dismissPressed = false;
      final pendingImport = createPendingImport(
        errorMessage: 'Import failed',
      );

      // Act
      await tester.pumpWidget(
        buildTestWidget(
          pendingImport: pendingImport,
          onDismiss: () => dismissPressed = true,
        ),
      );
      await tester.pumpAndSettle();

      // Open popup menu
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();

      // Tap cancel/dismiss
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Assert
      expect(dismissPressed, isTrue);
    });

    testWidgets('does not show retry option when onRetry is null', (tester) async {
      // Arrange
      final pendingImport = createPendingImport(
        errorMessage: 'Import failed',
      );

      // Act
      await tester.pumpWidget(
        buildTestWidget(
          pendingImport: pendingImport,
          onDismiss: () {},
        ),
      );
      await tester.pumpAndSettle();

      // Open popup menu
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Retry'), findsNothing);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('does not show dismiss option when onDismiss is null', (tester) async {
      // Arrange
      final pendingImport = createPendingImport(
        errorMessage: 'Import failed',
      );

      // Act
      await tester.pumpWidget(
        buildTestWidget(
          pendingImport: pendingImport,
          onRetry: () {},
        ),
      );
      await tester.pumpAndSettle();

      // Open popup menu
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Cancel'), findsNothing);
    });
  });
}
