part of 'saved_story_cubit.dart';

/// Events for SavedStory screen
///
/// Used for navigation and side effects (one-time presentation events).
/// Sealed class for exhaustive pattern matching.
sealed class SavedStoryEvent {
  const SavedStoryEvent();
}

/// Error event for showing exceptions to the user
class SavedStoryEventError extends SavedStoryEvent {
  const SavedStoryEventError(this.exception);

  final AppException exception;
}

/// Event for navigating to story viewer
class SavedStoryEventNavigateToViewer extends SavedStoryEvent {
  const SavedStoryEventNavigateToViewer(this.story);

  final Story story;
}

/// Event for story deleted successfully
class SavedStoryEventDeletedSuccessfully extends SavedStoryEvent {
  const SavedStoryEventDeletedSuccessfully(this.count);

  final int count;
}