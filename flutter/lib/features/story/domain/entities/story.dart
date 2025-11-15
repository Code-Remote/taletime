import 'package:equatable/equatable.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/story/domain/constants/story_constants.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';

class Story extends Equatable {
  const Story({
    required this.id,
    required this.title,
    required this.character,
    required this.setting,
    required this.pages,
    required this.createdAt,
    required this.ageGroup,
    required this.isComplete,
    this.currentPage = 0,
    this.storyTemplate,
  });

  final String id;
  final String title;
  final CharacterEntity character;
  final StorySetting setting;
  final List<StoryPage> pages;
  final DateTime createdAt;
  final AgeGroup ageGroup;
  final bool isComplete;
  final int currentPage;
  final String? storyTemplate;

  Story copyWith({
    String? id,
    String? title,
    CharacterEntity? character,
    StorySetting? setting,
    List<StoryPage>? pages,
    DateTime? createdAt,
    AgeGroup? ageGroup,
    bool? isComplete,
    int? currentPage,
    String? storyTemplate,
  }) {
    return Story(
      id: id ?? this.id,
      title: title ?? this.title,
      character: character ?? this.character,
      setting: setting ?? this.setting,
      pages: pages ?? this.pages,
      createdAt: createdAt ?? this.createdAt,
      ageGroup: ageGroup ?? this.ageGroup,
      isComplete: isComplete ?? this.isComplete,
      currentPage: currentPage ?? this.currentPage,
      storyTemplate: storyTemplate ?? this.storyTemplate,
    );
  }

  /// Whether the story has the correct number of pages (9)
  bool get hasValidStructure => StoryConstants.isValidStoryStructure(pages.length);

  /// Whether the current page is an event page (pages 3 or 6)
  bool get isCurrentPageEvent => StoryConstants.isEventPage(currentPage);

  /// Whether we're on the last page
  bool get isOnLastPage => StoryConstants.isLastPage(currentPage);

  /// Total number of pages expected in the story
  int get totalPages => StoryConstants.totalPages;

  /// Get the next page number or null if at the end
  int? get nextPageNumber => StoryConstants.getNextPage(currentPage);

  /// Get the previous page number or null if at the beginning
  int? get previousPageNumber => StoryConstants.getPreviousPage(currentPage);

  /// Whether we can navigate to the next page
  bool get canGoToNextPage => nextPageNumber != null && nextPageNumber! < pages.length;

  /// Whether we can navigate to the previous page
  bool get canGoToPreviousPage => previousPageNumber != null;

  /// Get the current page object
  StoryPage? get currentPageObject {
    if (currentPage >= 0 && currentPage < pages.length) {
      return pages[currentPage];
    }
    return null;
  }

  /// Human-readable progress text
  String get progressText => StoryConstants.getPageNumberingText(currentPage);

  /// Percentage of story completed
  double get completionPercentage {
    if (pages.isEmpty) return 0.0;
    return (currentPage + 1) / StoryConstants.totalPages;
  }

  /// Whether all event pages have events assigned
  bool get hasAllRequiredEvents {
    final eventPages = pages.where((page) => page.isEventPage).toList();
    return eventPages.length == StoryConstants.eventPageNumbers.length &&
        eventPages.every((page) => page.hasEvent);
  }

  @override
  List<Object?> get props => [
        id,
        title,
        character,
        setting,
        pages,
        createdAt,
        ageGroup,
        isComplete,
        currentPage,
        storyTemplate,
      ];
}