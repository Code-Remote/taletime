import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';

part 'story_tale_state.dart';
part 'story_tale_event.dart';

/// Cubit for StoryTale screen
///
/// Extends Cubit<StoryTaleState> (simplified BLoC).
/// Mixes in BlocPresentationMixin for event emission.
class StoryTaleCubit extends Cubit<StoryTaleState>
    with BlocPresentationMixin<StoryTaleState, StoryTaleEvent> {
  StoryTaleCubit({
    required StoryRepository repository,
  })  : _repository = repository,
        super(const StoryTaleState());

  final StoryRepository _repository;

  /// Loads the current story being created
  Future<void> handleLoadStory(String storyId) async {
    safeEmit(state.copyWith(isLoading: true, clearException: true));

    final result = await _repository.getStory(storyId);

    if (result.isSuccess) {
      final story = result.data;
      safeEmit(state.copyWith(
        isLoading: false,
        story: story,
        currentPageIndex: story.currentPage,
      ));
    } else {
      safeEmit(state.copyWith(isLoading: false, hasError: true));
      safeEmitPresentation(StoryTaleEventError(result.exception));
    }
  }

  /// Navigate to the next story page
  void handleNextPageTap() {
    if (!state.canGoNext) return;

    final nextIndex = state.currentPageIndex + 1;

    // Check if we're at the last page - emit completion event
    if (state.story != null && nextIndex == state.story!.pages.length - 1) {
      safeEmit(state.copyWith(currentPageIndex: nextIndex));
      // Don't emit completion yet - wait until they finish reading the last page
    } else {
      safeEmit(state.copyWith(currentPageIndex: nextIndex));
    }
  }

  /// Navigate to the previous story page
  void handlePreviousPageTap() {
    if (!state.canGoPrevious) return;

    final previousIndex = state.currentPageIndex - 1;
    safeEmit(state.copyWith(currentPageIndex: previousIndex));
  }

  /// Toggle text visibility for full image viewing
  void handleTextToggleTap() {
    safeEmit(state.copyWith(isTextVisible: !state.isTextVisible));
  }

  /// Handle choice selection on event pages
  /// This triggers story regeneration from the choice point onwards
  Future<void> handleChoiceSelected(int choiceIndex) async {
    if (!state.isCurrentPageEvent) return;
    if (state.currentPage?.event == null) return;
    if (state.story == null) return;

    final event = state.currentPage!.event!;
    if (choiceIndex < 0 || choiceIndex >= event.choices.length) return;

    // Show regeneration loading state
    safeEmit(state.copyWith(
      isRegeneratingStory: true,
      clearException: true,
    ));

    // Emit choice selected event
    safeEmitPresentation(StoryTaleEventChoiceSelected(choiceIndex));

    // Regenerate story from this choice point
    final result = await _repository.regenerateStoryFromChoice(
      story: state.story!,
      eventPageNumber: state.currentPageIndex,
      selectedChoiceIndex: choiceIndex,
    );

    if (result.isSuccess) {
      final regeneratedStory = result.data!;

      // Update state with regenerated story and move to next page
      safeEmit(state.copyWith(
        story: regeneratedStory,
        isRegeneratingStory: false,
        currentPageIndex: state.currentPageIndex + 1,
      ));
    } else {
      // Handle regeneration error
      safeEmit(state.copyWith(
        isRegeneratingStory: false,
        hasError: true,
      ));
      safeEmitPresentation(StoryTaleEventError(result.exception!));
    }
  }

  /// Handle story completion when user finishes last page
  void handleStoryCompleteTap() {
    if (!state.isLastPage) return;
    if (state.story == null) return;

    final completedStory = state.story!.copyWith(isComplete: true);
    safeEmitPresentation(StoryTaleEventCompleted(completedStory));
  }

  /// Jump to a specific page (useful for debugging or story navigation)
  void handleJumpToPage(int pageIndex) {
    if (state.story == null) return;
    if (pageIndex < 0 || pageIndex >= state.story!.pages.length) return;

    safeEmit(state.copyWith(currentPageIndex: pageIndex));
  }
}