import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';

part 'story_state.dart';
part 'story_event.dart';

/// Cubit for Story screen
///
/// Extends Cubit<StoryState> (simplified BLoC).
/// Mixes in BlocPresentationMixin for event emission.
class StoryCubit extends Cubit<StoryState>
    with BlocPresentationMixin<StoryState, StoryEvent> {
  StoryCubit({
    required StoryRepository repository,
  })  : _repository = repository,
        super(const StoryState());

  final StoryRepository _repository;

  /// Demo method showing the pattern for loading data
  Future<void> handleStoryTap() async {
    safeEmit(state.copyWith(isLoading: true));

    // TODO: Replace with your actual repository method
    // Note: This requires a story ID - you should pass it as a parameter
    final result = await _repository.getAllStories();

    if (result.isSuccess) {
      final stories = result.data!;
      if (stories.isNotEmpty) {
        safeEmit(state.copyWith(
          isLoading: false,
          story: stories.first,
        ));
      } else {
        safeEmit(state.copyWith(isLoading: false));
      }
    } else {
      safeEmit(state.copyWith(isLoading: false));
      safeEmitPresentation(StoryEventError(result.exception));
    }
  }

  /// Toggle text visibility for the current story page
  void handleToggleTextVisibility() {
    safeEmit(state.copyWith(isTextVisible: !state.isTextVisible));
  }

  /// Navigate to the next page
  void handleNextPageTap() {
    if (state.story == null) return;

    final story = state.story!;
    if (state.currentPageIndex < story.pages.length - 1) {
      safeEmit(state.copyWith(
        currentPageIndex: state.currentPageIndex + 1,
        isTextVisible: true, // Reset text visibility on page change
      ));
    }
  }

  /// Navigate to the previous page
  void handlePreviousPageTap() {
    if (state.currentPageIndex > 0) {
      safeEmit(state.copyWith(
        currentPageIndex: state.currentPageIndex - 1,
        isTextVisible: true, // Reset text visibility on page change
      ));
    }
  }

  /// Load a specific story
  Future<void> handleLoadStory(Story story) async {
    safeEmit(state.copyWith(
      story: story,
      currentPageIndex: 0,
      isTextVisible: true,
    ));
  }
}
