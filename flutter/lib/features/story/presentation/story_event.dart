part of 'story_cubit.dart';

/// Events for Story feature
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class StoryEvent {
  const StoryEvent();
}

/// Error event for showing exceptions to the user
class StoryErrorEvent extends StoryEvent {
  const StoryErrorEvent(this.exception);

  final AppException exception;
}


