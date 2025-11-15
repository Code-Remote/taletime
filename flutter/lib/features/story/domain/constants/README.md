# Story Structure Configuration

This directory contains constants and configuration for TaleTime's fixed story structure.

## Story Structure Rules

TaleTime stories follow a strict structure to ensure consistent, engaging experiences for children:

### Fixed Page Count
- **Total Pages**: 9 pages (fixed, never varies)
- **Page Numbering**: 0-indexed internally (0-8), displayed as 1-9 to users

### Event Pages
- **Event Locations**: Pages 3 and 6 (0-indexed)
- **Event Count**: 2 events per story
- **Choices per Event**: 2 choices

### Story Flow
1. **Pages 0-2**: Opening and setup (3 pages)
2. **Page 3**: First event with 2 choices
3. **Pages 4-5**: Story continues based on choice (2 pages)
4. **Page 6**: Second event with 2 choices
5. **Pages 7-8**: Resolution and ending (2 pages)

### Content Requirements
- **Happy Endings**: All stories must end positively
- **Age-Appropriate**: Content filtered by age group (3-5, 6-8, 9-12)
- **Sentences per Page**:
  - Ages 3-5: 3 sentences
  - Ages 6-8: 4 sentences
  - Ages 9-12: 5 sentences

## Usage

### Importing Constants

```dart
import 'package:taletime/features/story/domain/constants/story_constants.dart';

// Check total pages
final totalPages = StoryConstants.totalPages; // 9

// Check if a page is an event page
final isEvent = StoryConstants.isEventPage(3); // true
final isNotEvent = StoryConstants.isEventPage(2); // false

// Get page numbering
final displayNumber = StoryConstants.getDisplayPageNumber(0); // 1
final pageText = StoryConstants.getPageNumberingText(0); // "Page 1 of 9"
```

### Creating Stories

Use `StoryStructureBuilder` to create properly structured stories:

```dart
import 'package:taletime/features/story/domain/utils/story_structure_builder.dart';

// Create empty story with 9 placeholder pages
final story = StoryStructureBuilder.createEmptyStory(
  character: character,
  setting: setting,
  ageGroup: ageGroup,
);

// Update pages one at a time
final updatedStory = StoryStructureBuilder.updatePage(
  story: story,
  pageNumber: 0,
  text: 'Once upon a time...',
  imageUrl: 'https://...',
);

// Navigate pages
final nextPage = StoryStructureBuilder.goToNextPage(story);
final previousPage = StoryStructureBuilder.goToPreviousPage(story);
```

### Validating Stories

Use `StoryStructureValidator` to ensure stories meet requirements:

```dart
import 'package:taletime/features/story/domain/utils/story_structure_validator.dart';

// Validate complete story
final result = StoryStructureValidator.validateStory(story);
if (!result.isValid) {
  print(result.errorMessage);
}

// Validate single page
final pageResult = StoryStructureValidator.validatePage(page);

// Check if ready for events
final canAddFirstEvent = StoryStructureValidator.canAddEvent(story, 3);
final canAddSecondEvent = StoryStructureValidator.canAddEvent(story, 6);
```

## Implementation Details

### Story Entity
The `Story` entity includes helper methods for structure:

```dart
// Built-in validators
story.hasValidStructure; // true if 9 pages
story.hasAllRequiredEvents; // true if events on pages 3 and 6

// Navigation helpers
story.canGoToNextPage; // false on last page
story.canGoToPreviousPage; // false on first page
story.nextPageNumber; // null if on last page
story.previousPageNumber; // null if on first page

// Progress tracking
story.progressText; // "Page 3 of 9"
story.completionPercentage; // 0.33 (33%)
```

### StoryPage Entity
Each `StoryPage` knows its role:

```dart
page.isEventPage; // true for pages 3 and 6
page.hasEvent; // true if event is assigned
page.isLastPage; // true for page 8
page.displayPageNumber; // 1-indexed display number
page.pageNumberingText; // "Page 3 of 9"
```

## Testing

All story creation must verify:
1. ✅ Story has exactly 9 pages
2. ✅ Pages numbered 0-8 sequentially
3. ✅ Events exist on pages 3 and 6
4. ✅ No events on non-event pages
5. ✅ All pages have text content
6. ✅ Story ends with happy ending

## Future Considerations

While the current structure is fixed at 9 pages with events on pages 3 and 6:
- This could be made configurable per story type in future versions
- Different story lengths could be supported for different age groups
- Event frequency could vary based on user preferences

For MVP, the structure is intentionally fixed to simplify development and testing.
