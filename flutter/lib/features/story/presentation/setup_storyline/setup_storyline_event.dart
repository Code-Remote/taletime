part of 'setup_storyline_cubit.dart';

/// Events for SetupStoryline screen
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class SetupStorylineEvent {
  const SetupStorylineEvent();
}

/// Error event for showing exceptions to the user
class SetupStorylineEventError extends SetupStorylineEvent {
  const SetupStorylineEventError(this.exception);

  final AppException exception;
}

// Example: Additional events
class SetupStorylineEventSavedSuccessfully extends SetupStorylineEvent {
  const SetupStorylineEventSavedSuccessfully();
}

/// Event to navigate to story generation
class SetupStorylineEventNavigateToStoryGeneration extends SetupStorylineEvent {
  const SetupStorylineEventNavigateToStoryGeneration();
}