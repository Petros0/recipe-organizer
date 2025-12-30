/// State of the recipe import flow.
enum ImportState {
  /// No active import.
  idle,

  /// Creating request document.
  submitting,

  /// Setting up realtime subscription.
  subscribing,

  /// Showing skeleton, waiting for backend extraction.
  extracting,

  /// Import failed.
  error,
}
