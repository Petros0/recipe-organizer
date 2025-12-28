import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:recipe_organizer/l10n/l10n.dart';

/// Widget for adjusting recipe serving size.
class ServingScaler extends StatelessWidget {
  /// Creates a new [ServingScaler] instance.
  const ServingScaler({
    required this.currentServings,
    required this.onIncrement,
    required this.onDecrement,
    this.originalServings,
    super.key,
  });

  /// Current serving count.
  final int currentServings;

  /// Original serving count for reference.
  final int? originalServings;

  /// Callback when increment is pressed.
  final VoidCallback onIncrement;

  /// Callback when decrement is pressed.
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = context.l10n;

    final isScaled = originalServings != null && currentServings != originalServings;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colors.secondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.servings,
            style: theme.typography.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const SizedBox(width: 12),
          _buildButton(
            theme,
            Icons.remove,
            onDecrement,
            enabled: currentServings > 1,
          ),
          const SizedBox(width: 8),
          Container(
            constraints: const BoxConstraints(minWidth: 32),
            child: Text(
              '$currentServings',
              textAlign: TextAlign.center,
              style: theme.typography.base.copyWith(
                fontWeight: FontWeight.w600,
                color: isScaled ? theme.colors.primary : theme.colors.foreground,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildButton(
            theme,
            Icons.add,
            onIncrement,
            enabled: true,
          ),
          if (isScaled) ...[
            const SizedBox(width: 8),
            Text(
              '(${l10n.originalServings}: $originalServings)',
              style: theme.typography.xs.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildButton(
    FThemeData theme,
    IconData icon,
    VoidCallback onPressed, {
    required bool enabled,
  }) {
    return GestureDetector(
      onTap: enabled ? onPressed : null,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: enabled ? theme.colors.primary : theme.colors.muted,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? theme.colors.primaryForeground : theme.colors.mutedForeground,
        ),
      ),
    );
  }
}
