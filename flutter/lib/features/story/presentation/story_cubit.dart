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
    final result = await _repository.getStory();

    if (result.isSuccess) {
      final story = result.data!;
      safeEmit(state.copyWith(
        isLoading: false,
        story: story,
      ));
    } else {
      safeEmit(state.copyWith(isLoading: false));
      safeEmitPresentation(StoryErrorEvent(result.exception));
    }
  }

  // TODO: Add your additional cubit methods here
}
