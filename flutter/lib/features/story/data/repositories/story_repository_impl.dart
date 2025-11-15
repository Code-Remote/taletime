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
import 'package:taletime/features/story/domain/entities/story_event.dart';
import 'package:taletime/features/story/domain/constants/story_constants.dart';
import 'package:taletime/features/story/domain/exceptions/story_exceptions.dart';
import 'package:taletime/features/character/domain/repositories/character_repository.dart';
import 'package:taletime/features/user/domain/repositories/user_repository.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/utils/fallback_content_provider.dart';
import 'package:uuid/uuid.dart';

/// Repository implementation for Story
///
/// Coordinates between remote and local data sources.
class StoryRepositoryImpl implements StoryRepository {
  StoryRepositoryImpl({
    required StoryRemoteDataSource remoteDataSource,
    required StoryLocalDataSource localDataSource,
    required FirebaseAIService aiService,
    required CharacterRepository characterRepository,
    required UserRepository userRepository,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _aiService = aiService,
        _characterRepository = characterRepository,
        _userRepository = userRepository;

  final StoryRemoteDataSource _remoteDataSource;
  final StoryLocalDataSource _localDataSource;
  final FirebaseAIService _aiService;
  final CharacterRepository _characterRepository;
  final UserRepository _userRepository;
  final _uuid = const Uuid();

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
      // Validate that character has a reference image
      if (story.character.imageUrl == null || story.character.imageUrl!.isEmpty) {
        return Result.failure(
          AppException(message: 'Character reference image is required for scene generation'),
        );
      }

      // Generate story scene image using character reference for consistency
      final result = await _aiService.generateStorySceneImage(
        characterReferenceBase64: story.character.imageUrl!,
        characterName: story.character.name,
        characterType: story.character.type,
        sceneDescription: sceneDescription,
        setting: story.setting.name,
        ageGroup: story.ageGroup,
      );

      return result;
    } catch (e) {
      return Result.failure(
        AppException(message: 'Failed to generate page image: $e'),
      );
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

  @override
  Future<Result<Story, AppException>> generateFullStory({
    required String title,
    required String characterId,
    required StorySetting setting,
    required String storyTemplate,
  }) async {
    try {
      // Get the character
      final characterResult = await _characterRepository.getCharacterById(characterId);
      if (characterResult.isFailure) {
        return Result.failure(
          AppException(message: 'Character not found: ${characterResult.exception.message}'),
        );
      }
      var character = characterResult.data!;

      // Get the current user's age group
      final userResult = await _userRepository.getLocalUser();
      if (userResult.isFailure || userResult.data == null) {
        return Result.failure(
          AppException(message: 'User age group not found'),
        );
      }
      final ageGroup = userResult.data!.ageGroup ?? AgeGroup.middle;

      // Generate character reference image if not already exists
      if (character.imageUrl == null || character.imageUrl!.isEmpty) {
        final imageResult = await _aiService.generateCharacterImage(
          characterName: character.name,
          characterType: character.type,
          traits: character.traits,
          colors: character.colorPreferences,
          ageGroup: ageGroup,
          isReference: true,
        );

        if (imageResult.isFailure) {
          return Result.failure(
            AppException(
              message: 'Failed to generate character reference image: ${imageResult.exception.message}',
            ),
          );
        }

        // Update character with generated image
        character = character.copyWith(imageUrl: imageResult.data!);

        // Save updated character
        await _characterRepository.saveCharacter(character);
      }

      // Create story ID
      final storyId = _uuid.v4();

      // Generate all 9 pages
      final pages = <StoryPage>[];
      String? previousChoice;

      for (int pageNumber = 0; pageNumber < StoryConstants.totalPages; pageNumber++) {
        // Generate text content for the page
        final contentResult = await _aiService.generateStoryContent(
          characterName: character.name,
          characterType: character.type,
          traits: character.traits,
          setting: setting.name,
          storyTemplate: storyTemplate,
          pageNumber: pageNumber,
          ageGroup: ageGroup,
          previousChoice: previousChoice,
        );

        String pageText;
        if (contentResult.isFailure) {
          // Use fallback content if AI generation fails
          print('Warning: Failed to generate content for page $pageNumber, using fallback');
          pageText = FallbackContentProvider.getStoryText(
            ageGroup,
            pageNumber,
            characterName: character.name,
          );
        } else {
          pageText = contentResult.data!;
        }

        // Generate event for pages 3 and 6
        StoryEvent? event;
        if (StoryConstants.isEventPage(pageNumber)) {
          final eventNumber = pageNumber == StoryConstants.firstEventPage ? 1 : 2;
          final eventResult = await _aiService.generateStoryEvent(
            characterName: character.name,
            characterType: character.type,
            traits: character.traits,
            setting: setting.name,
            currentSituation: pageText,
            eventNumber: eventNumber,
            ageGroup: ageGroup,
          );

          if (eventResult.isSuccess) {
            final eventData = eventResult.data!;
            event = StoryEvent(
              id: _uuid.v4(),
              description: eventData.description,
              choices: [
                StoryChoice(
                  id: _uuid.v4(),
                  text: eventData.choice1Text,
                  icon: eventData.choice1Icon,
                ),
                StoryChoice(
                  id: _uuid.v4(),
                  text: eventData.choice2Text,
                  icon: eventData.choice2Icon,
                ),
              ],
            );
          } else {
            // Use fallback event data if AI generation fails
            print('Warning: Failed to generate event for page $pageNumber, using fallback');
            final fallbackEvent = FallbackContentProvider.getEventData(
              ageGroup,
              eventNumber,
              characterName: character.name,
            );
            event = StoryEvent(
              id: _uuid.v4(),
              description: fallbackEvent.description,
              choices: [
                StoryChoice(
                  id: _uuid.v4(),
                  text: fallbackEvent.choice1Text,
                  icon: fallbackEvent.choice1Icon,
                ),
                StoryChoice(
                  id: _uuid.v4(),
                  text: fallbackEvent.choice2Text,
                  icon: fallbackEvent.choice2Icon,
                ),
              ],
            );
          }
        }

        // Generate scene image for this page
        String? pageImageUrl;
        final imageResult = await _aiService.generateStorySceneImage(
          characterReferenceBase64: character.imageUrl!,
          characterName: character.name,
          characterType: character.type,
          sceneDescription: pageText,
          setting: setting.name,
          ageGroup: ageGroup,
        );

        if (imageResult.isSuccess) {
          pageImageUrl = imageResult.data!;
        } else {
          // Use fallback scene image if AI generation fails
          print('Warning: Failed to generate image for page $pageNumber, using fallback scene');
          pageImageUrl = FallbackContentProvider.getFallbackSceneImage(
            setting.name,
            ageGroup,
          );
        }

        // Create the page
        final page = StoryPage(
          pageNumber: pageNumber,
          text: pageText,
          imageUrl: pageImageUrl,
          event: event,
          isTextVisible: true,
        );

        pages.add(page);
      }

      // Create the story
      final story = Story(
        id: storyId,
        title: title,
        character: character,
        setting: setting,
        pages: pages,
        createdAt: DateTime.now(),
        ageGroup: ageGroup,
        isComplete: false,
        currentPage: 0,
        storyTemplate: storyTemplate,
      );

      // Save the story
      await _localDataSource.saveStory(story);

      return Result.success(story);
    } catch (e) {
      return Result.failure(
        AppException(message: 'Failed to generate full story: $e'),
      );
    }
  }

  @override
  Future<Result<Story, AppException>> regenerateStoryFromChoice({
    required Story story,
    required int eventPageNumber,
    required int selectedChoiceIndex,
  }) async {
    try {
      // Validate that this is an event page
      if (!StoryConstants.isEventPage(eventPageNumber)) {
        return Result.failure(
          AppException(
            message: 'Page $eventPageNumber is not an event page. Event pages are: ${StoryConstants.eventPageNumbers.join(", ")}',
          ),
        );
      }

      // Validate that the event page exists in the story
      if (eventPageNumber >= story.pages.length) {
        return Result.failure(
          AppException(message: 'Event page $eventPageNumber does not exist in the story'),
        );
      }

      final eventPage = story.pages[eventPageNumber];

      // Validate that the page has an event
      if (eventPage.event == null) {
        return Result.failure(
          AppException(message: 'Page $eventPageNumber does not have an event'),
        );
      }

      // Validate that the selected choice index is valid
      if (selectedChoiceIndex < 0 || selectedChoiceIndex >= eventPage.event!.choices.length) {
        return Result.failure(
          AppException(
            message: 'Invalid choice index $selectedChoiceIndex. Valid range: 0-${eventPage.event!.choices.length - 1}',
          ),
        );
      }

      // Get the selected choice text to pass as context
      final selectedChoice = eventPage.event!.choices[selectedChoiceIndex];
      final choiceText = selectedChoice.text;

      // Keep all pages up to and including the event page
      final keptPages = story.pages.sublist(0, eventPageNumber + 1);

      // Update the event page with the selected choice
      final updatedEventPage = eventPage.copyWith(
        event: eventPage.event!.copyWith(selectedChoice: selectedChoiceIndex),
      );
      keptPages[eventPageNumber] = updatedEventPage;

      // Regenerate all pages after the event page
      final newPages = <StoryPage>[];

      for (int pageNumber = eventPageNumber + 1; pageNumber < StoryConstants.totalPages; pageNumber++) {
        // Generate text content for the page with the choice as context
        final contentResult = await _aiService.generateStoryContent(
          characterName: story.character.name,
          characterType: story.character.type,
          traits: story.character.traits,
          setting: story.setting.name,
          storyTemplate: story.storyTemplate ?? '',
          pageNumber: pageNumber,
          ageGroup: story.ageGroup,
          previousChoice: choiceText,
        );

        String pageText;
        if (contentResult.isFailure) {
          // Use fallback content if AI generation fails
          print('Warning: Failed to regenerate content for page $pageNumber, using fallback');
          pageText = FallbackContentProvider.getStoryText(
            story.ageGroup,
            pageNumber,
            characterName: story.character.name,
          );
        } else {
          pageText = contentResult.data!;
        }

        // Generate event for page 6 if we're regenerating from page 3
        StoryEvent? event;
        if (StoryConstants.isEventPage(pageNumber)) {
          final eventResult = await _aiService.generateStoryEvent(
            characterName: story.character.name,
            characterType: story.character.type,
            traits: story.character.traits,
            setting: story.setting.name,
            currentSituation: pageText,
            eventNumber: 2, // This will be the second event (page 6)
            ageGroup: story.ageGroup,
          );

          if (eventResult.isSuccess) {
            final eventData = eventResult.data!;
            event = StoryEvent(
              id: _uuid.v4(),
              description: eventData.description,
              choices: [
                StoryChoice(
                  id: _uuid.v4(),
                  text: eventData.choice1Text,
                  icon: eventData.choice1Icon,
                ),
                StoryChoice(
                  id: _uuid.v4(),
                  text: eventData.choice2Text,
                  icon: eventData.choice2Icon,
                ),
              ],
            );
          } else {
            // Use fallback event data if AI generation fails
            print('Warning: Failed to regenerate event for page $pageNumber, using fallback');
            final fallbackEvent = FallbackContentProvider.getEventData(
              story.ageGroup,
              2, // This will be the second event (page 6)
              characterName: story.character.name,
            );
            event = StoryEvent(
              id: _uuid.v4(),
              description: fallbackEvent.description,
              choices: [
                StoryChoice(
                  id: _uuid.v4(),
                  text: fallbackEvent.choice1Text,
                  icon: fallbackEvent.choice1Icon,
                ),
                StoryChoice(
                  id: _uuid.v4(),
                  text: fallbackEvent.choice2Text,
                  icon: fallbackEvent.choice2Icon,
                ),
              ],
            );
          }
        }

        // Generate scene image for this page
        String? pageImageUrl;
        final imageResult = await _aiService.generateStorySceneImage(
          characterReferenceBase64: story.character.imageUrl!,
          characterName: story.character.name,
          characterType: story.character.type,
          sceneDescription: pageText,
          setting: story.setting.name,
          ageGroup: story.ageGroup,
        );

        if (imageResult.isSuccess) {
          pageImageUrl = imageResult.data!;
        } else {
          // Use fallback scene image if AI generation fails
          print('Warning: Failed to regenerate image for page $pageNumber, using fallback scene');
          pageImageUrl = FallbackContentProvider.getFallbackSceneImage(
            story.setting.name,
            story.ageGroup,
          );
        }

        // Create the new page
        final page = StoryPage(
          pageNumber: pageNumber,
          text: pageText,
          imageUrl: pageImageUrl,
          event: event,
          isTextVisible: true,
        );

        newPages.add(page);
      }

      // Combine kept pages with new regenerated pages
      final allPages = [...keptPages, ...newPages];

      // Create updated story
      final updatedStory = story.copyWith(pages: allPages);

      // Save the updated story
      await _localDataSource.updateStory(updatedStory);

      return Result.success(updatedStory);
    } catch (e) {
      return Result.failure(
        AppException(message: 'Failed to regenerate story from choice: $e'),
      );
    }
  }
}
