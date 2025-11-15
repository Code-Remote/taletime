import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/usecases/usecase.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';

class SaveStory implements UseCase<void, SaveStoryParams> {
  final StoryRepository repository;

  SaveStory(this.repository);

  @override
  Future<Result<void, AppException>> call(SaveStoryParams params) async {
    // Mark story as complete if all pages are generated
    final completeStory = params.story.copyWith(
      isComplete: params.story.pages.length >= 9,
    );

    return await repository.saveStory(completeStory);
  }
}

class SaveStoryParams {
  final Story story;

  SaveStoryParams({required this.story});
}