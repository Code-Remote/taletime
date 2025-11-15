part of 'story_tale_cubit.dart';

/// State definition for StoryTale screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class StoryTaleState extends Equatable {
  const StoryTaleState({
    this.isLoading = false,
    this.story,
  });

  final bool isLoading;
  final Story? story;

  // TODO: Add your additional state properties here
  // Example:
  // final List<Story> items;
  // final AppException? exception;

  StoryTaleState copyWith({
    bool? isLoading,
    Story? story,
  }) {
    return StoryTaleState(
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