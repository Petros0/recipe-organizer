import 'package:flutter/foundation.dart';
import 'package:recipe_organizer/features/home/model/recipe_request.dart';

/// Represents a pending recipe import with its current state.
@immutable
class PendingImport {
  /// Creates a new [PendingImport] instance.
  const PendingImport({
    required this.request,
    required this.userId,
    this.errorMessage,
    this.isSubscribed = false,
  });

  /// The underlying recipe request.
  final RecipeRequest request;

  /// Error message if import failed, null otherwise.
  final String? errorMessage;

  /// The user ID who initiated the import.
  final String userId;

  /// Whether the realtime subscription is established.
  final bool isSubscribed;

  /// Whether this import has failed.
  bool get hasError => errorMessage != null;

  /// Whether this import is still loading.
  bool get isLoading => !hasError;

  /// Whether this import is waiting for subscription.
  bool get isSubscribing => !isSubscribed && !hasError;

  /// Creates a copy with the given fields replaced.
  PendingImport copyWith({
    RecipeRequest? request,
    String? errorMessage,
    String? userId,
    bool? isSubscribed,
  }) {
    return PendingImport(
      request: request ?? this.request,
      errorMessage: errorMessage ?? this.errorMessage,
      userId: userId ?? this.userId,
      isSubscribed: isSubscribed ?? this.isSubscribed,
    );
  }

  /// Creates a copy with error cleared.
  PendingImport clearError() {
    return PendingImport(
      request: request,
      userId: userId,
      isSubscribed: isSubscribed,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PendingImport && other.request.id == request.id;
  }

  @override
  int get hashCode => request.id.hashCode;
}
