import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/usecases/usecase.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/story/domain/repositories/story_repository.dart';

class CreateStory implements UseCase<Story, CreateStoryParams> {
  final StoryRepository repository;

  CreateStory(this.repository);

  @override
  Future<Result<Story, AppException>> call(CreateStoryParams params) async {
    // Generate a title if not provided
    final title = params.title ?? _generateTitle(params.character, params.setting);

    return await repository.createStory(
      title: title,
      characterId: params.character.id,
      setting: params.setting,
      storyTemplate: params.storyTemplate,
    );
  }

  String _generateTitle(CharacterEntity character, StorySetting setting) {
    return '${character.name}\'s Adventure in ${setting.name}';
  }
}

class CreateStoryParams {
  final String? title;
  final CharacterEntity character;
  final StorySetting setting;
  final String storyTemplate;
  final AgeGroup ageGroup;

  CreateStoryParams({
    this.title,
    required this.character,
    required this.setting,
    required this.storyTemplate,
    required this.ageGroup,
  });
}