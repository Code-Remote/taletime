part of 'story_cubit.dart';

/// State definition for Story screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class StoryState extends Equatable {
  const StoryState({
    this.isLoading = false,
    this.story,
    this.currentPageIndex = 0,
    this.isTextVisible = true,
  });

  final bool isLoading;
  final Story? story;
  final int currentPageIndex;
  final bool isTextVisible;

  StoryState copyWith({
    bool? isLoading,
    Story? story,
    int? currentPageIndex,
    bool? isTextVisible,
  }) {
    return StoryState(
      isLoading: isLoading ?? this.isLoading,
      story: story ?? this.story,
      currentPageIndex: currentPageIndex ?? this.currentPageIndex,
      isTextVisible: isTextVisible ?? this.isTextVisible,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    story,
    currentPageIndex,
    isTextVisible,
  ];
}
