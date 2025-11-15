import 'package:taletime/features/story/domain/constants/story_constants.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';

/// Utility class for validating and enforcing story structure rules
class StoryStructureValidator {
  StoryStructureValidator._();

  /// Validates that a story follows the required structure
  static StoryValidationResult validateStory(Story story) {
    final errors = <String>[];

    // Check page count
    if (!story.hasValidStructure) {
      errors.add(
        'Story must have exactly ${StoryConstants.totalPages} pages, '
        'but has ${story.pages.length}',
      );
    }

    // Check event pages
    if (!story.hasAllRequiredEvents) {
      errors.add(
        'Story must have events on pages ${StoryConstants.eventPageNumbers.map((p) => p + 1).join(" and ")}',
      );
    }

    // Validate page numbering
    for (int i = 0; i < story.pages.length; i++) {
      final page = story.pages[i];
      if (page.pageNumber != i) {
        errors.add(
          'Page at index $i has incorrect page number ${page.pageNumber}',
        );
      }
    }

    // Validate event pages have events
    for (final pageNumber in StoryConstants.eventPageNumbers) {
      if (pageNumber < story.pages.length) {
        final page = story.pages[pageNumber];
        if (page.isEventPage && !page.hasEvent) {
          errors.add(
            'Event page ${page.displayPageNumber} is missing an event',
          );
        }
      }
    }

    // Validate non-event pages don't have events
    for (final page in story.pages) {
      if (!page.isEventPage && page.hasEvent) {
        errors.add(
          'Page ${page.displayPageNumber} should not have an event',
        );
      }
    }

    return StoryValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }

  /// Validates a single story page
  static PageValidationResult validatePage(StoryPage page) {
    final errors = <String>[];

    // Check if page number is valid
    if (page.pageNumber < 0 || page.pageNumber >= StoryConstants.totalPages) {
      errors.add(
        'Page number ${page.pageNumber} is out of valid range (0-${StoryConstants.lastPage})',
      );
    }

    // Check if event pages have events
    if (page.isEventPage && !page.hasEvent) {
      errors.add(
        'Event page ${page.displayPageNumber} must have an event',
      );
    }

    // Check if non-event pages don't have events
    if (!page.isEventPage && page.hasEvent) {
      errors.add(
        'Page ${page.displayPageNumber} should not have an event',
      );
    }

    // Check text content
    if (page.text.trim().isEmpty) {
      errors.add('Page ${page.displayPageNumber} has no text content');
    }

    return PageValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }

  /// Creates a skeleton story structure with placeholder pages
  static List<StoryPage> createStoryStructure() {
    return List.generate(
      StoryConstants.totalPages,
      (index) => StoryPage(
        pageNumber: index,
        text: '',
        isTextVisible: true,
      ),
    );
  }

  /// Checks if a page should have an event based on its number
  static bool shouldHaveEvent(int pageNumber) {
    return StoryConstants.isEventPage(pageNumber);
  }

  /// Gets the indices of all event pages
  static List<int> getEventPageIndices() {
    return List.from(StoryConstants.eventPageNumbers);
  }

  /// Gets the indices of all non-event pages
  static List<int> getNonEventPageIndices() {
    return List.generate(StoryConstants.totalPages, (i) => i)
        .where((i) => !StoryConstants.isEventPage(i))
        .toList();
  }
}

/// Result of story validation
class StoryValidationResult {
  const StoryValidationResult({
    required this.isValid,
    required this.errors,
  });

  final bool isValid;
  final List<String> errors;

  String get errorMessage => errors.join('\n');
}

/// Result of page validation
class PageValidationResult {
  const PageValidationResult({
    required this.isValid,
    required this.errors,
  });

  final bool isValid;
  final List<String> errors;

  String get errorMessage => errors.join('\n');
}
