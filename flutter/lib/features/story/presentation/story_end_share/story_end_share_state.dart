part of 'story_end_share_cubit.dart';

/// State definition for StoryEndShare screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class StoryEndShareState extends Equatable {
  const StoryEndShareState({
    this.isLoading = false,
    this.isSaving = false,
    this.isSharing = false,
    this.isSaved = false,
    this.story,
  });

  final bool isLoading;
  final bool isSaving;
  final bool isSharing;
  final bool isSaved;
  final Story? story;

  bool get hasError => false;

  StoryEndShareState copyWith({
    bool? isLoading,
    bool? isSaving,
    bool? isSharing,
    bool? isSaved,
    Story? story,
    bool clearException = false,
  }) {
    return StoryEndShareState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isSharing: isSharing ?? this.isSharing,
      isSaved: isSaved ?? this.isSaved,
      story: story ?? this.story,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isSaving,
    isSharing,
    isSaved,
    story,
  ];
}