part of 'saved_story_cubit.dart';

/// State definition for SavedStory screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class SavedStoryState extends Equatable {
  const SavedStoryState({
    this.isLoading = false,
    this.stories = const [],
    this.isDeleteMode = false,
    this.selectedStoryIds = const [],
    this.hasError = false,
    this.exception,
  });

  final bool isLoading;
  final List<Story> stories;
  final bool isDeleteMode;
  final List<String> selectedStoryIds;
  final bool hasError;
  final AppException? exception;

  /// Whether we have any saved stories
  bool get hasStories => stories.isNotEmpty;

  /// Whether we have any selected stories for deletion
  bool get hasSelectedStories => selectedStoryIds.isNotEmpty;

  /// Number of selected stories
  int get selectedCount => selectedStoryIds.length;

  SavedStoryState copyWith({
    bool? isLoading,
    List<Story>? stories,
    bool? isDeleteMode,
    List<String>? selectedStoryIds,
    bool? hasError,
    AppException? exception,
    bool clearException = false,
  }) {
    return SavedStoryState(
      isLoading: isLoading ?? this.isLoading,
      stories: stories ?? this.stories,
      isDeleteMode: isDeleteMode ?? this.isDeleteMode,
      selectedStoryIds: selectedStoryIds ?? this.selectedStoryIds,
      hasError: clearException ? false : (hasError ?? this.hasError),
      exception: clearException ? null : (exception ?? this.exception),
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    stories,
    isDeleteMode,
    selectedStoryIds,
    hasError,
    exception,
  ];
}