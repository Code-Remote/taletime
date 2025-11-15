import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/usecases/usecase.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';

/// Use case for generating a complete 9-page story with events and happy ending
///
/// This use case orchestrates the generation of a full story including:
/// - All 9 pages of content
/// - Events on pages 3 and 6 with choices
/// - Age-appropriate text length and complexity
/// - Happy ending on the final page
class GenerateFullStory implements UseCase<Story, GenerateFullStoryParams> {
  final StoryRepository repository;

  GenerateFullStory(this.repository);

  @override
  Future<Result<Story, AppException>> call(GenerateFullStoryParams params) async {
    // Validate parameters
    if (params.title.isEmpty) {
      return Result.failure(
        AppException(message: 'Story title cannot be empty'),
      );
    }

    if (params.characterId.isEmpty) {
      return Result.failure(
        AppException(message: 'Character ID cannot be empty'),
      );
    }

    if (params.storyTemplate.isEmpty) {
      return Result.failure(
        AppException(message: 'Story template cannot be empty'),
      );
    }

    // Generate the full story
    final result = await repository.generateFullStory(
      title: params.title,
      characterId: params.characterId,
      setting: params.setting,
      storyTemplate: params.storyTemplate,
    );

    return result;
  }
}

class GenerateFullStoryParams {
  final String title;
  final String characterId;
  final StorySetting setting;
  final String storyTemplate;

  GenerateFullStoryParams({
    required this.title,
    required this.characterId,
    required this.setting,
    required this.storyTemplate,
  });
}
