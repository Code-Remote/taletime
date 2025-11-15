import 'package:taletime/core/services/local_storage_service.dart';
import 'package:taletime/features/story/domain/entities/story.dart';

/// Local data source for Story
///
/// Handles local storage operations using LocalStorageService.
class StoryLocalDataSource {
  StoryLocalDataSource({
    required LocalStorageService localStorageService,
  }) : _localStorageService = localStorageService;

  final LocalStorageService _localStorageService;

  // Story storage key prefix
  static const String _storiesKey = 'stories';

  /// Saves a story to local storage
  Future<void> saveStory(Story story) async {
    // TODO: Implement story serialization and saving
    // await _localStorageService.save('$_storiesKey_${story.id}', story.toJson());
  }

  /// Gets a story from local storage
  Future<Story?> getStory(String id) async {
    // TODO: Implement story retrieval and deserialization
    // final json = await _localStorageService.get('$_storiesKey_$id');
    // return json != null ? Story.fromJson(json) : null;
    return null;
  }

  /// Gets all stories from local storage
  Future<List<Story>> getAllStories() async {
    // TODO: Implement retrieval of all stories
    // final keys = await _localStorageService.getKeys();
    // final storyKeys = keys.where((key) => key.startsWith(_storiesKey));
    // final stories = <Story>[];
    // for (final key in storyKeys) {
    //   final json = await _localStorageService.get(key);
    //   if (json != null) {
    //     stories.add(Story.fromJson(json));
    //   }
    // }
    // return stories;
    return [];
  }

  /// Deletes a story from local storage
  Future<void> deleteStory(String id) async {
    // TODO: Implement story deletion
    // await _localStorageService.remove('$_storiesKey_$id');
  }

  /// Updates an existing story in local storage
  Future<void> updateStory(Story story) async {
    // TODO: Implement story update
    await saveStory(story);
  }
}
