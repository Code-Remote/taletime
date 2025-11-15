import 'package:taletime/features/story/domain/repositories/story_repository.dart';
import 'package:taletime/features/story/data/datasources/story_remote_datasource.dart';
import 'package:taletime/features/story/data/datasources/story_local_datasource.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/services/firebase_ai_service.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/story/domain/entities/story_template.dart';
import 'package:taletime/features/story/domain/exceptions/story_exceptions.dart';

/// Repository implementation for Story
///
/// Coordinates between remote and local data sources.
class StoryRepositoryImpl implements StoryRepository {
  StoryRepositoryImpl({
    required StoryRemoteDataSource remoteDataSource,
    required StoryLocalDataSource localDataSource,
    required FirebaseAIService aiService,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _aiService = aiService;

  final StoryRemoteDataSource _remoteDataSource;
  final StoryLocalDataSource _localDataSource;
  final FirebaseAIService _aiService;

  @override
  Future<Result<Story, AppException>> createStory({
    required String title,
    required String characterId,
    required StorySetting setting,
    required String storyTemplate,
  }) async {
    try {
      // TODO: Implement story creation with AI generation
      return Result.failure(AppException(message: 'Story creation not implemented yet'));
    } catch (e) {
      return Result.failure(AppException(message: 'Failed to create story: $e'));
    }
  }

  @override
  Future<Result<void, AppException>> saveStory(Story story) async {
    try {
      await _localDataSource.saveStory(story);
      return Result.success(null);
    } catch (e) {
      return Result.failure(AppException(message: 'Failed to save story: $e'));
    }
  }

  @override
  Future<Result<Story, AppException>> getStory(String id) async {
    try {
      final story = await _localDataSource.getStory(id);
      if (story != null) {
        return Result.success(story);
      }
      return Result.failure(AppException(message: 'Story not found'));
    } catch (e) {
      return Result.failure(AppException(message: 'Failed to get story: $e'));
    }
  }

  @override
  Future<Result<List<Story>, AppException>> getAllStories() async {
    try {
      final stories = await _localDataSource.getAllStories();
      return Result.success(stories);
    } catch (e) {
      return Result.failure(AppException(message: 'Failed to get stories: $e'));
    }
  }

  @override
  Future<Result<void, AppException>> deleteStory(String id) async {
    try {
      await _localDataSource.deleteStory(id);
      return Result.success(null);
    } catch (e) {
      return Result.failure(AppException(message: 'Failed to delete story: $e'));
    }
  }

  @override
  Future<Result<void, AppException>> deleteStories(List<String> ids) async {
    try {
      for (final id in ids) {
        await _localDataSource.deleteStory(id);
      }
      return Result.success(null);
    } catch (e) {
      return Result.failure(AppException(message: 'Failed to delete stories: $e'));
    }
  }

  @override
  Future<Result<void, AppException>> updateStory(Story story) async {
    try {
      await _localDataSource.updateStory(story);
      return Result.success(null);
    } catch (e) {
      return Result.failure(AppException(message: 'Failed to update story: $e'));
    }
  }

  @override
  Future<Result<List<StorySetting>, AppException>> getStorySettings() async {
    try {
      // Return the default story settings
      return Result.success(StorySettingConstants.defaultSettings);
    } catch (e) {
      return Result.failure(AppException(message: 'Failed to get story settings: $e'));
    }
  }

  @override
  Future<Result<List<StoryTemplate>, AppException>> getStoryTemplates() async {
    try {
      // Return the default story templates
      return Result.success(StoryTemplateConstants.defaultTemplates);
    } catch (e) {
      return Result.failure(AppException(message: 'Failed to get story templates: $e'));
    }
  }

  @override
  Future<Result<String, AppException>> generatePageContent({
    required Story story,
    required int pageNumber,
    String? previousChoice,
  }) async {
    try {
      // Validate that story has required data
      if (story.storyTemplate == null || story.storyTemplate!.isEmpty) {
        return Result.failure(
          AppException(message: 'Story template is required for content generation'),
        );
      }

      // Generate story content using Firebase AI with age-appropriate settings
      final result = await _aiService.generateStoryContent(
        characterName: story.character.name,
        characterType: story.character.type,
        traits: story.character.traits,
        setting: story.setting.name,
        storyTemplate: story.storyTemplate!,
        pageNumber: pageNumber,
        ageGroup: story.ageGroup,
        previousChoice: previousChoice,
      );

      return result;
    } catch (e) {
      return Result.failure(
        AppException(message: 'Failed to generate page content: $e'),
      );
    }
  }

  @override
  Future<Result<String, AppException>> generatePageImage({
    required Story story,
    required String sceneDescription,
    required int pageNumber,
  }) async {
    try {
      // TODO: Implement with Firebase AI and NanoBanana
      return Result.failure(AppException(message: 'Image generation not implemented yet'));
    } catch (e) {
      return Result.failure(AppException(message: 'Failed to generate image: $e'));
    }
  }

  @override
  Future<Result<Story, AppException>> updateStoryPage({
    required String storyId,
    required StoryPage page,
  }) async {
    try {
      final storyResult = await getStory(storyId);
      if (storyResult.isFailure) {
        return Result.failure(storyResult.exception!);
      }

      final story = storyResult.data!;
      final updatedPages = List<StoryPage>.from(story.pages);

      // Find and replace the page
      final pageIndex = updatedPages.indexWhere((p) => p.pageNumber == page.pageNumber);
      if (pageIndex != -1) {
        updatedPages[pageIndex] = page;
      } else {
        updatedPages.add(page);
      }

      final updatedStory = story.copyWith(pages: updatedPages);
      await _localDataSource.updateStory(updatedStory);

      return Result.success(updatedStory);
    } catch (e) {
      return Result.failure(AppException(message: 'Failed to update story page: $e'));
    }
  }
}
