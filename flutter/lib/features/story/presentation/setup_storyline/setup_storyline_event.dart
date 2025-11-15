part of 'setup_storyline_cubit.dart';

/// Events for SetupStoryline screen
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class SetupStorylineEvent {
  const SetupStorylineEvent();
}

/// Error event for showing exceptions to the user
class SetupStorylineErrorEvent extends SetupStorylineEvent {
  const SetupStorylineErrorEvent(this.exception);

  final AppException exception;
}

// Example: Additional events
class SetupStorylineSavedSuccessfully extends SetupStorylineEvent {
  const SetupStorylineSavedSuccessfully();
}

/// Event to navigate to story generation
class SetupStorylineNavigateToStoryGeneration extends SetupStorylineEvent {
  const SetupStorylineNavigateToStoryGeneration();
}