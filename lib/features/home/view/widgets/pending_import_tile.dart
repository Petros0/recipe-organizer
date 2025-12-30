import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:recipe_organizer/common/common.dart';
import 'package:recipe_organizer/features/home/state/pending_import.dart';
import 'package:recipe_organizer/l10n/l10n.dart';

/// A tile that displays a pending import in loading or error state.
class PendingImportTile extends StatelessWidget {
  /// Creates a new [PendingImportTile] instance.
  const PendingImportTile({
    required this.pendingImport,
    this.onRetry,
    this.onDismiss,
    super.key,
  });

  /// The pending import to display.
  final PendingImport pendingImport;

  /// Callback when retry is pressed on an error.
  final VoidCallback? onRetry;

  /// Callback when dismiss is pressed on an error.
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    if (pendingImport.hasError) {
      return _buildErrorTile(context);
    }
    return _buildLoadingTile(context);
  }

  Widget _buildLoadingTile(BuildContext context) {
    final theme = context.theme;
    final l10n = context.l10n;

    final statusText = pendingImport.isSubscribing ? l10n.connectingToServer : l10n.extractingRecipe;

    return FTile.raw(
      enabled: false,
      style: (style) => style.copyWith(
        margin: const EdgeInsets.only(bottom: 4),
      ),
      child: Row(
        spacing: 12,
        children: [
          const Expanded(
            child: LoadingShimmer(width: 56, height: 56),
          ),
          Expanded(
            flex: 2,
            child: Column(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const LoadingShimmer(width: 120, height: 16),
                const LoadingShimmer(width: 120, height: 16),
                Row(
                  spacing: 8,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.colors.primary,
                      ),
                    ),
                    Text(
                      statusText,
                      style: theme.typography.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorTile(BuildContext context) {
    final theme = context.theme;
    final l10n = context.l10n;

    return FTile(
      prefix: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 56,
          height: 56,
          color: theme.colors.destructive.withValues(alpha: 0.1),
          child: Center(
            child: Icon(
              Icons.error_outline,
              size: 24,
              color: theme.colors.destructive,
            ),
          ),
        ),
      ),
      title: Text(
        l10n.importFailed,
        style: TextStyle(color: theme.colors.destructive),
      ),
      subtitle: Text(
        pendingImport.errorMessage ?? l10n.importFailed,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      suffix: PopupMenuButton<String>(
        icon: Icon(
          Icons.more_vert,
          color: theme.colors.mutedForeground,
          size: 20,
        ),
        padding: EdgeInsets.zero,
        onSelected: (value) {
          if (value == 'retry') {
            onRetry?.call();
          } else if (value == 'dismiss') {
            onDismiss?.call();
          }
        },
        itemBuilder: (context) => [
          if (onRetry != null)
            PopupMenuItem(
              value: 'retry',
              child: Row(
                children: [
                  Icon(Icons.refresh, size: 18, color: theme.colors.foreground),
                  const SizedBox(width: 8),
                  Text(l10n.retryButton),
                ],
              ),
            ),
          if (onDismiss != null)
            PopupMenuItem(
              value: 'dismiss',
              child: Row(
                children: [
                  Icon(Icons.close, size: 18, color: theme.colors.destructive),
                  const SizedBox(width: 8),
                  Text(l10n.cancelButton),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
