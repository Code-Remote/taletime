import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/extensions/bloc_base_extensions.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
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
    safeEmit(state.copyWith(isLoading: true));

    final result = await _repository.getStory(storyId);

    if (result.isSuccess) {
      final story = result.data!;
      safeEmit(state.copyWith(
        isLoading: false,
        story: story,
      ));
    } else {
      safeEmit(state.copyWith(isLoading: false));
      safeEmitPresentation(StoryTaleErrorEvent(result.exception!));
    }
  }

  // TODO: Add methods for:
  // - handleNextPage() - Navigate to next story page
  // - handlePreviousPage() - Navigate to previous page
  // - handleChoiceSelected(int choiceIndex) - Handle event choice selection
  // - handleTextToggle() - Toggle text visibility for full image view
}