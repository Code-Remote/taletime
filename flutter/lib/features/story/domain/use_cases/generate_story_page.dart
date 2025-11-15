import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/usecases/usecase.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_event.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';

class GenerateStoryPage implements UseCase<StoryPage, GenerateStoryPageParams> {
  final StoryRepository repository;

  GenerateStoryPage(this.repository);

  @override
  Future<Result<StoryPage, AppException>> call(GenerateStoryPageParams params) async {
    // Generate text content for the page
    final contentResult = await repository.generatePageContent(
      story: params.story,
      pageNumber: params.pageNumber,
      previousChoice: params.previousChoice,
    );

    if (contentResult.isFailure) {
      return Result.failure(contentResult.exception!);
    }

    // Generate image for the page
    final imageResult = await repository.generatePageImage(
      story: params.story,
      sceneDescription: contentResult.data!,
      pageNumber: params.pageNumber,
    );

    if (imageResult.isFailure) {
      return Result.failure(imageResult.exception!);
    }

    // Create the story page
    final page = StoryPage(
      pageNumber: params.pageNumber,
      text: contentResult.data!,
      imageUrl: imageResult.data,
      event: params.pageNumber == 3 || params.pageNumber == 6 ? params.event : null,
      isTextVisible: true,
    );

    // Update the story with the new page
    final updatedStoryResult = await repository.updateStoryPage(
      storyId: params.story.id,
      page: page,
    );

    if (updatedStoryResult.isFailure) {
      return Result.failure(updatedStoryResult.exception!);
    }

    return Result.success(page);
  }
}

class GenerateStoryPageParams {
  final Story story;
  final int pageNumber;
  final String? previousChoice;
  final StoryEvent? event;

  GenerateStoryPageParams({
    required this.story,
    required this.pageNumber,
    this.previousChoice,
    this.event,
  });
}