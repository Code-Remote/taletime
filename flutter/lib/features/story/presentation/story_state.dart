part of 'story_cubit.dart';

/// State definition for Story screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class StoryState extends Equatable {
  const StoryState({
    this.isLoading = false,
    this.hasError = false,
    this.story,
    this.currentPageIndex = 0,
    this.isTextVisible = true,
    this.exception,
  });

  final bool isLoading;
  final bool hasError;
  final Story? story;
  final int currentPageIndex;
  final bool isTextVisible;
  final AppException? exception;

  StoryState copyWith({
    bool? isLoading,
    bool? hasError,
    Story? story,
    int? currentPageIndex,
    bool? isTextVisible,
    AppException? exception,
    bool clearException = false,
  }) {
    return StoryState(
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      story: story ?? this.story,
      currentPageIndex: currentPageIndex ?? this.currentPageIndex,
      isTextVisible: isTextVisible ?? this.isTextVisible,
      exception: clearException ? null : (exception ?? this.exception),
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    hasError,
    story,
    currentPageIndex,
    isTextVisible,
    exception,
  ];
}
