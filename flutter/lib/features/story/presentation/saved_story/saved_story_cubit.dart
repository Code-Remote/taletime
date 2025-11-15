import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';

part 'saved_story_state.dart';
part 'saved_story_event.dart';

/// Cubit for SavedStory screen
///
/// Extends Cubit<SavedStoryState> (simplified BLoC).
/// Mixes in BlocPresentationMixin for event emission.
class SavedStoryCubit extends Cubit<SavedStoryState>
    with BlocPresentationMixin<SavedStoryState, SavedStoryEvent> {
  SavedStoryCubit({
    required StoryRepository repository,
  })  : _repository = repository,
        super(const SavedStoryState()) {
    _loadStories();
  }

  final StoryRepository _repository;

  /// Load all saved stories
  Future<void> _loadStories() async {
    safeEmit(state.copyWith(isLoading: true, clearException: true));

    final result = await _repository.getAllStories();

    if (result.isSuccess) {
      final stories = result.data!;
      // Sort by creation date (newest first)
      stories.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      safeEmit(state.copyWith(
        isLoading: false,
        stories: stories,
      ));
    } else {
      final exception = result.exception!;
      safeEmit(state.copyWith(
        isLoading: false,
        hasError: true,
        exception: exception,
      ));
      safeEmitPresentation(SavedStoryEventError(exception));
    }
  }

  /// Handle story tap - navigate to story viewer
  void handleStoryTap(Story story) {
    if (state.isDeleteMode) {
      // In delete mode, toggle selection instead of navigating
      handleToggleStorySelection(story.id);
    } else {
      // Navigate to story viewer
      safeEmitPresentation(SavedStoryEventNavigateToViewer(story));
    }
  }

  /// Toggle delete mode
  void handleToggleDeleteMode() {
    safeEmit(state.copyWith(
      isDeleteMode: !state.isDeleteMode,
      selectedStoryIds: [], // Clear selection when toggling mode
    ));
  }

  /// Toggle story selection for deletion
  void handleToggleStorySelection(String storyId) {
    final currentSelection = List<String>.from(state.selectedStoryIds);

    if (currentSelection.contains(storyId)) {
      currentSelection.remove(storyId);
    } else {
      currentSelection.add(storyId);
    }

    safeEmit(state.copyWith(selectedStoryIds: currentSelection));
  }

  /// Delete a single story
  Future<void> handleDeleteSingleStory(String storyId) async {
    safeEmit(state.copyWith(isLoading: true, clearException: true));

    final result = await _repository.deleteStory(storyId);

    if (result.isSuccess) {
      // Reload stories after deletion
      await _loadStories();
      safeEmitPresentation(const SavedStoryEventDeletedSuccessfully(1));
    } else {
      final exception = result.exception!;
      safeEmit(state.copyWith(
        isLoading: false,
        hasError: true,
        exception: exception,
      ));
      safeEmitPresentation(SavedStoryEventError(exception));
    }
  }

  /// Delete selected stories (bulk delete)
  Future<void> handleDeleteSelectedStories() async {
    if (!state.hasSelectedStories) return;

    safeEmit(state.copyWith(isLoading: true, clearException: true));

    final storyIds = state.selectedStoryIds;
    final result = await _repository.deleteStories(storyIds);

    if (result.isSuccess) {
      final deletedCount = storyIds.length;

      // Exit delete mode and reload stories
      safeEmit(state.copyWith(
        isDeleteMode: false,
        selectedStoryIds: [],
      ));

      await _loadStories();
      safeEmitPresentation(SavedStoryEventDeletedSuccessfully(deletedCount));
    } else {
      final exception = result.exception!;
      safeEmit(state.copyWith(
        isLoading: false,
        hasError: true,
        exception: exception,
      ));
      safeEmitPresentation(SavedStoryEventError(exception));
    }
  }

  /// Refresh stories list
  Future<void> handleRefresh() async {
    await _loadStories();
  }
}