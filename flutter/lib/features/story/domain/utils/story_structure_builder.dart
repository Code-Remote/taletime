import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/story/domain/constants/story_constants.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:uuid/uuid.dart';

/// Builder class for creating stories with the correct structure
///
/// This class ensures that all stories are created with:
/// - Exactly 9 pages
/// - Events on pages 3 and 6
/// - Proper page numbering
class StoryStructureBuilder {
  StoryStructureBuilder._();

  /// Creates an empty story structure with placeholder pages
  ///
  /// Returns a Story with 9 empty pages, ready to be filled with content
  static Story createEmptyStory({
    required CharacterEntity character,
    required StorySetting setting,
    required AgeGroup ageGroup,
    String? title,
    String? storyTemplate,
  }) {
    final uuid = const Uuid();
    final storyId = uuid.v4();

    // Create 9 empty pages
    final pages = List.generate(
      StoryConstants.totalPages,
      (index) => StoryPage(
        pageNumber: index,
        text: '',
        isTextVisible: true,
      ),
    );

    return Story(
      id: storyId,
      title: title ?? 'Untitled Story',
      character: character,
      setting: setting,
      pages: pages,
      createdAt: DateTime.now(),
      ageGroup: ageGroup,
      isComplete: false,
      currentPage: 0,
      storyTemplate: storyTemplate,
    );
  }

  /// Creates a story with partial content
  ///
  /// Use this when you want to create a story with some pages already filled
  /// and leave others as placeholders
  static Story createPartialStory({
    required CharacterEntity character,
    required StorySetting setting,
    required AgeGroup ageGroup,
    required Map<int, String> pageContents,
    String? title,
    String? storyTemplate,
    int currentPage = 0,
  }) {
    final uuid = const Uuid();
    final storyId = uuid.v4();

    // Create pages, using provided content or empty placeholders
    final pages = List.generate(
      StoryConstants.totalPages,
      (index) => StoryPage(
        pageNumber: index,
        text: pageContents[index] ?? '',
        isTextVisible: true,
      ),
    );

    return Story(
      id: storyId,
      title: title ?? 'Untitled Story',
      character: character,
      setting: setting,
      pages: pages,
      createdAt: DateTime.now(),
      ageGroup: ageGroup,
      isComplete: false,
      currentPage: currentPage,
      storyTemplate: storyTemplate,
    );
  }

  /// Updates a story page with new content
  ///
  /// Returns a new Story instance with the updated page
  static Story updatePage({
    required Story story,
    required int pageNumber,
    String? text,
    String? imageUrl,
    bool? isTextVisible,
  }) {
    if (pageNumber < 0 || pageNumber >= StoryConstants.totalPages) {
      throw ArgumentError('Invalid page number: $pageNumber');
    }

    final updatedPages = List<StoryPage>.from(story.pages);
    final currentPage = updatedPages[pageNumber];

    updatedPages[pageNumber] = currentPage.copyWith(
      text: text,
      imageUrl: imageUrl,
      isTextVisible: isTextVisible,
    );

    return story.copyWith(pages: updatedPages);
  }

  /// Adds content to the next empty page
  ///
  /// Returns the updated story and the page number that was filled
  static ({Story story, int pageNumber}) fillNextEmptyPage({
    required Story story,
    required String text,
    String? imageUrl,
  }) {
    // Find the first empty page
    final emptyPageIndex = story.pages.indexWhere(
      (page) => page.text.trim().isEmpty,
    );

    if (emptyPageIndex == -1) {
      throw StateError('No empty pages available');
    }

    final updatedStory = updatePage(
      story: story,
      pageNumber: emptyPageIndex,
      text: text,
      imageUrl: imageUrl,
    );

    return (story: updatedStory, pageNumber: emptyPageIndex);
  }

  /// Checks if the story structure is ready for events
  ///
  /// Returns true if pages 0-2 are filled (event on page 3 can be added)
  /// or pages 0-5 are filled (event on page 6 can be added)
  static bool canAddEvent(Story story, int eventPageNumber) {
    if (!StoryConstants.isEventPage(eventPageNumber)) {
      return false;
    }

    // Check if all pages before the event page are filled
    for (int i = 0; i < eventPageNumber; i++) {
      if (i >= story.pages.length || story.pages[i].text.trim().isEmpty) {
        return false;
      }
    }

    return true;
  }

  /// Gets the list of page numbers that still need content
  static List<int> getEmptyPageNumbers(Story story) {
    final emptyPages = <int>[];
    for (int i = 0; i < story.pages.length; i++) {
      if (story.pages[i].text.trim().isEmpty) {
        emptyPages.add(i);
      }
    }
    return emptyPages;
  }

  /// Gets the count of filled pages
  static int getFilledPageCount(Story story) {
    return story.pages.where((page) => page.text.trim().isNotEmpty).length;
  }

  /// Checks if the story is complete (all pages filled)
  static bool isStoryComplete(Story story) {
    return getFilledPageCount(story) == StoryConstants.totalPages &&
        story.hasAllRequiredEvents;
  }

  /// Marks a story as complete
  static Story markComplete(Story story) {
    if (!isStoryComplete(story)) {
      throw StateError('Cannot mark incomplete story as complete');
    }

    return story.copyWith(
      isComplete: true,
      currentPage: StoryConstants.lastPage,
    );
  }

  /// Resets a story to start from the beginning
  static Story resetToBeginning(Story story) {
    return story.copyWith(currentPage: 0);
  }

  /// Advances to the next page
  static Story goToNextPage(Story story) {
    if (!story.canGoToNextPage) {
      throw StateError('Already on the last page');
    }

    return story.copyWith(currentPage: story.nextPageNumber);
  }

  /// Goes back to the previous page
  static Story goToPreviousPage(Story story) {
    if (!story.canGoToPreviousPage) {
      throw StateError('Already on the first page');
    }

    return story.copyWith(currentPage: story.previousPageNumber);
  }
}
