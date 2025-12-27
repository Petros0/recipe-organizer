/// State of the recipe import flow.
enum ImportState {
  /// No active import.
  idle,

  /// Creating request document.
  submitting,

  /// Showing skeleton, waiting for backend extraction.
  extracting,

  /// Import failed.
  error,
}
