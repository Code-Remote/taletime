part of 'story_tale_cubit.dart';

/// State definition for StoryTale screen
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class StoryTaleState extends Equatable {
  const StoryTaleState({
    this.isLoading = false,
    this.story,
    this.currentPageIndex = 0,
    this.isTextVisible = true,
    this.hasError = false,
    this.exception,
    this.isGeneratingImage = false,
    this.isRegeneratingStory = false,
  });

  final bool isLoading;
  final Story? story;
  final int currentPageIndex;
  final bool isTextVisible;
  final bool hasError;
  final AppException? exception;
  final bool isGeneratingImage;
  final bool isRegeneratingStory;

  /// Whether we can navigate to next page
  bool get canGoNext => story != null && currentPageIndex < (story!.pages.length - 1);

  /// Whether we can navigate to previous page
  bool get canGoPrevious => currentPageIndex > 0;

  /// Current page being displayed
  StoryPage? get currentPage {
    if (story == null || currentPageIndex >= story!.pages.length) return null;
    return story!.pages[currentPageIndex];
  }

  /// Whether current page is an event page (pages 3 or 6, 0-indexed)
  bool get isCurrentPageEvent {
    return currentPage?.isEventPage ?? false;
  }

  /// Whether current page is the last page
  bool get isLastPage {
    return currentPage?.isLastPage ?? false;
  }

  /// Human-readable page numbering text
  String get pageNumberingText {
    return currentPage?.pageNumberingText ?? '';
  }

  StoryTaleState copyWith({
    bool? isLoading,
    Story? story,
    int? currentPageIndex,
    bool? isTextVisible,
    bool? hasError,
    AppException? exception,
    bool clearException = false,
    bool? isGeneratingImage,
    bool? isRegeneratingStory,
  }) {
    return StoryTaleState(
      isLoading: isLoading ?? this.isLoading,
      story: story ?? this.story,
      currentPageIndex: currentPageIndex ?? this.currentPageIndex,
      isTextVisible: isTextVisible ?? this.isTextVisible,
      hasError: hasError ?? this.hasError,
      exception: clearException ? null : exception ?? this.exception,
      isGeneratingImage: isGeneratingImage ?? this.isGeneratingImage,
      isRegeneratingStory: isRegeneratingStory ?? this.isRegeneratingStory,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    story,
    currentPageIndex,
    isTextVisible,
    hasError,
    exception,
    isGeneratingImage,
    isRegeneratingStory,
  ];
}