part of 'story_end_share_cubit.dart';

/// Events for StoryEndShare screen
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class StoryEndShareEvent {
  const StoryEndShareEvent();
}

/// Error event for showing exceptions to the user
class StoryEndShareErrorEvent extends StoryEndShareEvent {
  const StoryEndShareErrorEvent(this.exception);

  final AppException exception;
}

/// Story saved successfully event
class StoryEndShareSavedSuccessfully extends StoryEndShareEvent {
  const StoryEndShareSavedSuccessfully();
}

/// Story shared successfully event
class StoryEndShareSharedSuccessfully extends StoryEndShareEvent {
  const StoryEndShareSharedSuccessfully();
}

/// Navigate to main menu event
class StoryEndShareNavigateToMainMenu extends StoryEndShareEvent {
  const StoryEndShareNavigateToMainMenu();
}

/// Navigate to create new story event
class StoryEndShareNavigateToNewStory extends StoryEndShareEvent {
  const StoryEndShareNavigateToNewStory();
}