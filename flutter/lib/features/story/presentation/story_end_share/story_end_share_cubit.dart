import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';

part 'story_end_share_state.dart';
part 'story_end_share_event.dart';

/// Cubit for StoryEndShare screen
///
/// Extends Cubit<StoryEndShareState> (simplified BLoC).
/// Mixes in BlocPresentationMixin for event emission.
class StoryEndShareCubit extends Cubit<StoryEndShareState>
    with BlocPresentationMixin<StoryEndShareState, StoryEndShareEvent> {
  StoryEndShareCubit({
    required StoryRepository repository,
    required Story story,
  })  : _repository = repository,
        super(StoryEndShareState(story: story));

  final StoryRepository _repository;

  /// Handle save story button tap
  Future<void> handleSaveStoryTap() async {
    if (state.story == null || state.isSaved) {
      return;
    }

    safeEmit(state.copyWith(isSaving: true));

    // Mark story as complete before saving
    final completeStory = state.story!.copyWith(isComplete: true);
    final result = await _repository.saveStory(completeStory);

    if (result.isSuccess) {
      safeEmit(state.copyWith(
        isSaving: false,
        isSaved: true,
        story: completeStory,
      ));
      safeEmitPresentation(const StoryEndShareSavedSuccessfully());
    } else {
      safeEmit(state.copyWith(isSaving: false));
      safeEmitPresentation(StoryEndShareErrorEvent(result.exception!));
    }
  }

  /// Handle share story button tap
  Future<void> handleShareStoryTap() async {
    if (state.story == null) {
      return;
    }

    // TODO: Implement share functionality using share_plus package
    // For now, just emit a success event
    safeEmit(state.copyWith(isSharing: true));

    // Simulate sharing delay
    await Future.delayed(const Duration(milliseconds: 500));

    safeEmit(state.copyWith(isSharing: false));
    safeEmitPresentation(const StoryEndShareSharedSuccessfully());
  }

  /// Handle new story button tap
  void handleNewStoryTap() {
    safeEmitPresentation(const StoryEndShareNavigateToNewStory());
  }

  /// Handle main menu button tap
  void handleMainMenuTap() {
    safeEmitPresentation(const StoryEndShareNavigateToMainMenu());
  }
}