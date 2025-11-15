part of 'story_tale_cubit.dart';

/// Events for StoryTale screen
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class StoryTaleEvent {
  const StoryTaleEvent();
}

/// Error event for showing exceptions to the user
class StoryTaleErrorEvent extends StoryTaleEvent {
  const StoryTaleErrorEvent(this.exception);

  final AppException exception;
}

// Example: Additional events
class StoryTaleSavedSuccessfully extends StoryTaleEvent {
  const StoryTaleSavedSuccessfully();
}