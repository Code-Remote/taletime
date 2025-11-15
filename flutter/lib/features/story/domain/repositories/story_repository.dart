import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/story/domain/entities/story_template.dart';

/// Repository interface for Story
///
/// Defines the contract between presentation and data layers.
abstract class StoryRepository {
  /// Creates a new story with the given parameters
  Future<Result<Story, AppException>> createStory({
    required String title,
    required String characterId,
    required StorySetting setting,
    required String storyTemplate,
  });

  /// Saves a story to local storage
  Future<Result<void, AppException>> saveStory(Story story);

  /// Fetches a saved story by ID
  Future<Result<Story, AppException>> getStory(String id);

  /// Fetches all saved stories
  Future<Result<List<Story>, AppException>> getAllStories();

  /// Deletes a story from local storage
  Future<Result<void, AppException>> deleteStory(String id);

  /// Deletes multiple stories
  Future<Result<void, AppException>> deleteStories(List<String> ids);

  /// Updates an existing story
  Future<Result<void, AppException>> updateStory(Story story);

  /// Gets available story settings
  Future<Result<List<StorySetting>, AppException>> getStorySettings();

  /// Gets available story templates
  Future<Result<List<StoryTemplate>, AppException>> getStoryTemplates();

  /// Generates story content for a page
  Future<Result<String, AppException>> generatePageContent({
    required Story story,
    required int pageNumber,
    String? previousChoice,
  });

  /// Generates an image for a story page
  Future<Result<String, AppException>> generatePageImage({
    required Story story,
    required String sceneDescription,
    required int pageNumber,
  });

  /// Updates a specific page in the story
  Future<Result<Story, AppException>> updateStoryPage({
    required String storyId,
    required StoryPage page,
  });

  /// Generates a complete 9-page story with events and happy ending
  Future<Result<Story, AppException>> generateFullStory({
    required String title,
    required String characterId,
    required StorySetting setting,
    required String storyTemplate,
  });

  /// Regenerates story pages from a choice point onwards
  /// This is called when a user makes a choice at an event page (pages 3 or 6)
  /// It regenerates all pages after the event page with the selected choice influencing the narrative
  Future<Result<Story, AppException>> regenerateStoryFromChoice({
    required Story story,
    required int eventPageNumber,
    required int selectedChoiceIndex,
  });
}
