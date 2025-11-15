/// Story structure constants for TaleTime
///
/// Defines the fixed structure for all stories:
/// - Stories are always 9 pages long
/// - Events occur on pages 3 and 6
/// - All stories must have happy endings

class StoryConstants {
  StoryConstants._();

  /// Total number of pages in every story
  static const int totalPages = 9;

  /// Page numbers where events occur (0-indexed)
  static const List<int> eventPageNumbers = [3, 6];

  /// Page number for the first event (0-indexed)
  static const int firstEventPage = 3;

  /// Page number for the second event (0-indexed)
  static const int secondEventPage = 6;

  /// Last page number (0-indexed)
  static const int lastPage = 8;

  /// Number of choices per event
  static const int choicesPerEvent = 2;

  /// Checks if a given page number is an event page
  static bool isEventPage(int pageNumber) {
    return eventPageNumbers.contains(pageNumber);
  }

  /// Checks if a page is the last page
  static bool isLastPage(int pageNumber) {
    return pageNumber == lastPage;
  }

  /// Gets the next page number or null if already at the end
  static int? getNextPage(int currentPage) {
    if (currentPage >= lastPage) return null;
    return currentPage + 1;
  }

  /// Gets the previous page number or null if at the beginning
  static int? getPreviousPage(int currentPage) {
    if (currentPage <= 0) return null;
    return currentPage - 1;
  }

  /// Validates that a story has the correct structure
  static bool isValidStoryStructure(int pageCount) {
    return pageCount == totalPages;
  }

  /// Gets human-readable page number (1-indexed)
  static int getDisplayPageNumber(int pageNumber) {
    return pageNumber + 1;
  }

  /// Gets 0-indexed page number from display number
  static int getPageNumberFromDisplay(int displayNumber) {
    return displayNumber - 1;
  }

  /// Story content requirements
  static const int minSentencesPerPage = 3;
  static const int maxSentencesPerPage = 5;

  /// Age-specific sentence counts
  static const Map<String, int> sentencesByAge = {
    'ages3to5': 3,
    'ages6to8': 4,
    'ages9to12': 5,
  };

  /// Page numbering format for display
  static String getPageNumberingText(int currentPage) {
    return 'Page ${getDisplayPageNumber(currentPage)} of $totalPages';
  }

  /// Story ending requirements
  static const bool mustHaveHappyEnding = true;
  static const String happyEndingGuideline =
      'All stories must conclude with a positive, happy ending appropriate for children';
}
