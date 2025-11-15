part of 'story_cubit.dart';

/// State definition for Story screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class StoryState extends Equatable {
  const StoryState({
    this.isLoading = false,
    this.story,
  });

  final bool isLoading;
  final StoryEntity? story;

  // TODO: Add your additional state properties here
  // Example:
  // final List<Story> items;
  // final AppException? exception;

  StoryState copyWith({
    bool? isLoading,
    StoryEntity? story,
  }) {
    return StoryState(
      isLoading: isLoading ?? this.isLoading,
      story: story ?? this.story,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    story,
    // TODO: Add your additional state properties to props
  ];
}
