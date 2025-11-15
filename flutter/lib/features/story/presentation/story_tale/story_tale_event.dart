part of 'story_tale_cubit.dart';

/// Events for StoryTale screen
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class StoryTaleEvent {
  const StoryTaleEvent();
}

/// Error event for showing exceptions to the user
class StoryTaleEventError extends StoryTaleEvent {
  const StoryTaleEventError(this.exception);

  final AppException exception;
}

/// Event when story is completed
class StoryTaleEventCompleted extends StoryTaleEvent {
  const StoryTaleEventCompleted(this.story);

  final Story story;
}

/// Event when choice is selected on event page
class StoryTaleEventChoiceSelected extends StoryTaleEvent {
  const StoryTaleEventChoiceSelected(this.choiceIndex);

  final int choiceIndex;
}