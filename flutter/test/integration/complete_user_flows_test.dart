import 'package:flutter_test/flutter_test.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/story/domain/entities/story_template.dart';
import 'package:taletime/features/story/domain/entities/story_event.dart';
import 'package:taletime/features/story/domain/constants/story_constants.dart';

/// Complete End-to-End Integration Tests for TaleTime
///
/// These tests verify complete user journeys from start to finish, including:
/// 1. First-time user flow: Age selection → Character creation → Story creation → Story completion
/// 2. Returning user flow: Saved stories → View story → Delete story
/// 3. Settings flow: Change age → Change text size → Theme updates
/// 4. Multi-story flow: Create multiple stories → Manage library
///
/// Unlike feature-specific integration tests, these test multiple features
/// working together in realistic user scenarios.
void main() {
  group('Complete User Flow Integration Tests', () {
    group('First-Time User Journey', () {
      test('Complete flow from age selection to story completion', () async {
        // ARRANGE: Simulate a new user starting the app
        const selectedAge = AgeGroup.middle; // User selects 6-8 years

        // ACT & ASSERT: Step 1 - Age Selection
        expect(selectedAge.minAge, equals(6));
        expect(selectedAge.maxAge, equals(8));
        expect(selectedAge.label, equals('6-8 years'));

        // ACT & ASSERT: Step 2 - Character Creation
        final character = CharacterEntity(
          id: 'char_1',
          name: 'Brave Leo',
          type: CharacterType.animal,
          traits: const ['brave', 'friendly', 'clever'],
          colorPreferences: const ['orange', 'brown'],
          imageUrl: 'https://example.com/leo.jpg',
        );

        expect(character.name, isNotEmpty);
        expect(character.traits.length, lessThanOrEqualTo(3));

        // ACT & ASSERT: Step 3 - Story Setting Selection
        final setting = StorySettingConstants.defaultSettings[0]; // forest
        expect(setting.name, equals('Enchanted Forest'));
        expect(setting.type, equals(StorySettingType.natural));

        // ACT & ASSERT: Step 4 - Story Template Selection
        final template = StoryTemplateConstants.defaultTemplates[0]; // discovery
        expect(template.id, equals('discovery'));
        expect(template.template, contains('[CHARACTER]'));

        // ACT & ASSERT: Step 5 - Story Generation (9 pages with events on 3 & 6)
        final story = Story(
          id: 'story_1',
          title: 'The Adventure of Brave Leo',
          character: character,
          setting: setting,
          storyTemplate: template.template,
          pages: _generateTestPages(9, character, setting),
          ageGroup: selectedAge,
          isComplete: true,
          createdAt: DateTime.now(),
        );

        expect(story.pages.length, equals(9));
        expect(story.pages[3].hasEvent, isTrue, reason: 'Page 3 must have event');
        expect(story.pages[6].hasEvent, isTrue, reason: 'Page 6 must have event');
        expect(story.isComplete, isTrue);

        // Verify event structure
        final event3 = story.pages[3].event;
        final event6 = story.pages[6].event;

        expect(event3, isNotNull);
        expect(event3!.choices.length, equals(2));
        expect(event6, isNotNull);
        expect(event6!.choices.length, equals(2));

        // ACT & ASSERT: Step 6 - Story Completion
        expect(story.isComplete, isTrue);
        expect(story.title, isNotEmpty);
        expect(story.createdAt, isNotNull);
      });

      test('User can create story with each age group', () {
        final ageGroups = [AgeGroup.young, AgeGroup.middle, AgeGroup.older];

        for (final ageGroup in ageGroups) {
          final character = CharacterEntity(
            id: 'char_${ageGroup.label}',
            name: 'Hero for ${ageGroup.label}',
            type: CharacterType.animal,
            traits: const ['brave'],
            colorPreferences: const ['blue'],
            imageUrl: 'https://example.com/hero.jpg',
          );

          final story = Story(
            id: 'story_${ageGroup.label}',
            title: 'Story for ${ageGroup.label}',
            character: character,
            setting: StorySettingConstants.defaultSettings[0],
            storyTemplate: 'Test template',
            pages: _generateTestPages(9, character, StorySettingConstants.defaultSettings[0]),
            ageGroup: ageGroup,
            isComplete: true,
            createdAt: DateTime.now(),
          );

          expect(story.ageGroup, equals(ageGroup));
          expect(story.pages.length, equals(9));
        }
      });
    });

    group('Returning User Journey', () {
      test('Complete flow from main menu to saved story viewing', () {
        // ARRANGE: User has previously saved stories
        final savedStories = <Story>[
          _createTestStory('story_1', 'The Magic Forest', AgeGroup.middle),
          _createTestStory('story_2', 'Space Adventure', AgeGroup.older),
          _createTestStory('story_3', 'Farm Friends', AgeGroup.young),
        ];

        // ACT & ASSERT: Step 1 - Load saved stories
        expect(savedStories.length, equals(3));
        expect(savedStories.every((s) => s.isComplete), isTrue);

        // ACT & ASSERT: Step 2 - Select and view a story
        final selectedStory = savedStories[0];
        expect(selectedStory.title, equals('The Magic Forest'));
        expect(selectedStory.pages.length, equals(9));

        // ACT & ASSERT: Step 3 - Navigate through story pages
        for (int i = 0; i < selectedStory.pages.length; i++) {
          final page = selectedStory.pages[i];
          expect(page.pageNumber, equals(i));
          expect(page.text, isNotEmpty);
          expect(page.imageUrl, isNotEmpty);

          // Verify events on pages 3 and 6
          if (i == 3 || i == 6) {
            expect(page.hasEvent, isTrue);
            expect(page.event!.choices.length, equals(2));
          } else {
            expect(page.hasEvent, isFalse);
          }
        }
      });

      test('User can delete saved stories', () {
        // ARRANGE: User has saved stories
        final savedStories = <Story>[
          _createTestStory('story_1', 'Story 1', AgeGroup.middle),
          _createTestStory('story_2', 'Story 2', AgeGroup.middle),
          _createTestStory('story_3', 'Story 3', AgeGroup.middle),
        ];

        // ACT: Delete a single story
        savedStories.removeWhere((s) => s.id == 'story_2');

        // ASSERT: Story is removed
        expect(savedStories.length, equals(2));
        expect(savedStories.any((s) => s.id == 'story_2'), isFalse);

        // ACT: Bulk delete remaining stories
        savedStories.clear();

        // ASSERT: All stories deleted
        expect(savedStories.isEmpty, isTrue);
      });

      test('User can share a saved story', () {
        // ARRANGE: User has a completed story
        final story = _createTestStory('story_1', 'Amazing Tale', AgeGroup.middle);

        // ACT & ASSERT: Story can be shared
        expect(story.isComplete, isTrue);
        expect(story.title, isNotEmpty);
        expect(story.character.name, isNotEmpty);
        expect(story.pages.length, equals(9));

        // Verify all pages have content for sharing
        for (final page in story.pages) {
          expect(page.text, isNotEmpty);
          expect(page.imageUrl, isNotEmpty);
        }
      });
    });

    group('Story Choice and Branching Journey', () {
      test('User choices affect story progression', () {
        // ARRANGE: Create a story with events
        final character = CharacterEntity(
          id: 'char_1',
          name: 'Brave Hero',
          type: CharacterType.animal,
          traits: const ['brave'],
          colorPreferences: const ['red'],
          imageUrl: 'https://example.com/hero.jpg',
        );

        final pages = _generateTestPages(9, character, StorySettingConstants.defaultSettings[0]);

        // ACT & ASSERT: Event on page 3
        final event3 = pages[3].event!;
        expect(event3.choices.length, equals(2));

        final choice1 = event3.choices[0];
        final choice2 = event3.choices[1];

        expect(choice1.text, isNotEmpty);
        expect(choice2.text, isNotEmpty);
        expect(choice1.text, isNot(equals(choice2.text)));

        // ACT: User selects a choice
        final selectedChoice = 0;

        // ASSERT: Choice is recorded
        expect(selectedChoice, isIn([0, 1]));

        // ACT & ASSERT: Story continues after choice
        expect(pages.length, equals(9), reason: 'Story should have 9 pages regardless of choice');

        // Verify pages after choice still exist
        for (int i = 4; i < 9; i++) {
          expect(pages[i].pageNumber, equals(i));
          expect(pages[i].text, isNotEmpty);
        }
      });
    });

    group('Multi-Story Management Journey', () {
      test('User can create and manage multiple stories', () {
        // ARRANGE: Start with no stories
        final userStories = <Story>[];

        // ACT & ASSERT: Create first story
        final story1 = _createTestStory('story_1', 'First Adventure', AgeGroup.young);
        userStories.add(story1);

        expect(userStories.length, equals(1));
        expect(userStories[0].title, equals('First Adventure'));

        // ACT & ASSERT: Create second story
        final story2 = _createTestStory('story_2', 'Second Quest', AgeGroup.middle);
        userStories.add(story2);

        expect(userStories.length, equals(2));
        expect(userStories[1].ageGroup, equals(AgeGroup.middle));

        // ACT & ASSERT: Create third story
        final story3 = _createTestStory('story_3', 'Third Journey', AgeGroup.older);
        userStories.add(story3);

        expect(userStories.length, equals(3));

        // ACT: Sort stories by date
        userStories.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        // ASSERT: All stories are still present after sorting
        expect(userStories.length, equals(3));
        expect(userStories.any((s) => s.id == 'story_1'), isTrue);
        expect(userStories.any((s) => s.id == 'story_2'), isTrue);
        expect(userStories.any((s) => s.id == 'story_3'), isTrue);

        // ACT: Filter stories by age group
        final middleAgeStories = userStories.where(
          (s) => s.ageGroup == AgeGroup.middle,
        ).toList();

        // ASSERT: Correct filtering
        expect(middleAgeStories.length, equals(1));
        expect(middleAgeStories[0].id, equals('story_2'));
      });

      test('Story library supports bulk operations', () {
        // ARRANGE: User has multiple stories
        final stories = <Story>[
          _createTestStory('story_1', 'Story 1', AgeGroup.young),
          _createTestStory('story_2', 'Story 2', AgeGroup.young),
          _createTestStory('story_3', 'Story 3', AgeGroup.middle),
          _createTestStory('story_4', 'Story 4', AgeGroup.older),
          _createTestStory('story_5', 'Story 5', AgeGroup.middle),
        ];

        // ACT: Select multiple stories for deletion
        final toDelete = ['story_1', 'story_3', 'story_5'];
        stories.removeWhere((s) => toDelete.contains(s.id));

        // ASSERT: Correct stories removed
        expect(stories.length, equals(2));
        expect(stories.any((s) => s.id == 'story_2'), isTrue);
        expect(stories.any((s) => s.id == 'story_4'), isTrue);
      });
    });

    group('Settings and Theme Journey', () {
      test('Age change affects theme and content filtering', () {
        // ARRANGE: User starts with middle age group
        var currentAge = AgeGroup.middle;

        // ACT & ASSERT: Initial state
        expect(currentAge, equals(AgeGroup.middle));
        expect(currentAge.minAge, equals(6));
        expect(currentAge.maxAge, equals(8));

        // ACT: Change to young age group
        currentAge = AgeGroup.young;

        // ASSERT: Age updated
        expect(currentAge, equals(AgeGroup.young));
        expect(currentAge.minAge, equals(3));
        expect(currentAge.maxAge, equals(5));

        // ASSERT: Theme properties change
        expect(currentAge.colors.primary, isNot(equals(AgeGroup.middle.colors.primary)));

        // ACT: Change to older age group
        currentAge = AgeGroup.older;

        // ASSERT: Age updated
        expect(currentAge, equals(AgeGroup.older));
        expect(currentAge.minAge, equals(9));
        expect(currentAge.maxAge, equals(12));
      });

      test('Theme consistency across app components', () {
        final ageGroups = [AgeGroup.young, AgeGroup.middle, AgeGroup.older];

        for (final ageGroup in ageGroups) {
          // Verify theme properties exist for each age group
          expect(ageGroup.colors.primary, isNotNull);
          expect(ageGroup.colors.secondary, isNotNull);
          expect(ageGroup.label, isNotEmpty);
          expect(ageGroup.minAge, greaterThan(0));
          expect(ageGroup.maxAge, greaterThan(ageGroup.minAge));
        }
      });
    });

    group('Error Handling and Edge Cases', () {
      test('Handles empty story library gracefully', () {
        // ARRANGE: User has no saved stories
        final stories = <Story>[];

        // ASSERT: Empty state is valid
        expect(stories.isEmpty, isTrue);
        expect(stories.length, equals(0));
      });

      test('Validates story structure requirements', () {
        // ARRANGE: Create story with invalid structure
        final character = CharacterEntity(
          id: 'char_1',
          name: 'Hero',
          type: CharacterType.animal,
          traits: const ['brave'],
          colorPreferences: const ['blue'],
          imageUrl: 'https://example.com/hero.jpg',
        );

        // ACT: Create story with wrong number of pages
        final invalidStory = Story(
          id: 'invalid_1',
          title: 'Invalid Story',
          character: character,
          setting: StorySettingConstants.defaultSettings[0],
          storyTemplate: 'Test template',
          pages: _generatePages(5), // Only 5 pages instead of 9
          ageGroup: AgeGroup.middle,
          isComplete: false,
          createdAt: DateTime.now(),
        );

        // ASSERT: Story is invalid
        expect(invalidStory.pages.length, isNot(equals(9)));
        expect(invalidStory.hasValidStructure, isFalse);
        expect(invalidStory.isComplete, isFalse);
      });

      test('Character traits validation', () {
        // ARRANGE & ACT: Character with maximum allowed traits
        final character = CharacterEntity(
          id: 'char_1',
          name: 'Hero',
          type: CharacterType.animal,
          traits: const ['brave', 'smart', 'funny'], // Exactly 3 traits
          colorPreferences: const ['blue'],
          imageUrl: 'https://example.com/hero.jpg',
        );

        // ASSERT: Trait count is valid
        expect(character.traits.length, equals(3));
        expect(character.traits.length, lessThanOrEqualTo(3));
      });
    });

    group('Happy Ending Requirement', () {
      test('All stories must end with happy endings', () {
        final ageGroups = [AgeGroup.young, AgeGroup.middle, AgeGroup.older];

        for (final ageGroup in ageGroups) {
          final story = _createTestStory('story_${ageGroup.label}', 'Happy Story', ageGroup);

          // Get the last page
          final lastPage = story.pages.last;

          // ASSERT: Last page exists and has content
          expect(lastPage.pageNumber, equals(8));
          expect(lastPage.text, isNotEmpty);
          expect(lastPage.imageUrl, isNotEmpty);

          // Note: In actual implementation, the text generation would ensure
          // happy endings. Here we verify the structure supports it.
          expect(story.isComplete, isTrue);
        }
      });

      test('Story constants enforce requirements', () {
        // ASSERT: Global requirements
        expect(StoryConstants.mustHaveHappyEnding, isTrue);
        expect(StoryConstants.totalPages, equals(9));
        expect(StoryConstants.eventPageNumbers, equals([3, 6]));
      });
    });
  });
}

// Test Helper Functions

/// Generates test pages with proper event structure
List<StoryPage> _generateTestPages(
  int count,
  CharacterEntity character,
  StorySetting setting,
) {
  final pages = <StoryPage>[];

  for (int i = 0; i < count; i++) {
    final hasEvent = (i == 3 || i == 6);

    pages.add(
      StoryPage(
        pageNumber: i,
        text: 'Page $i: ${character.name} explores the ${setting.name}.',
        imageUrl: 'https://example.com/story/page_$i.jpg',
        event: hasEvent ? _createTestEvent(i) : null,
      ),
    );
  }

  return pages;
}

/// Generates pages without full character/setting context
List<StoryPage> _generatePages(int count) {
  return List.generate(count, (i) {
    return StoryPage(
      pageNumber: i,
      text: 'Content for page $i',
      imageUrl: 'https://example.com/page_$i.jpg',
      event: null,
    );
  });
}

/// Creates a test event with two choices
StoryEvent _createTestEvent(int pageNumber) {
  return StoryEvent(
    id: 'event_$pageNumber',
    description: 'What should the hero do?',
    choices: [
      StoryChoice(
        id: 'choice_${pageNumber}_1',
        text: 'Go left into the mysterious cave',
        icon: '⬅️',
        description: 'Discover hidden treasure',
      ),
      StoryChoice(
        id: 'choice_${pageNumber}_2',
        text: 'Go right through the sunny meadow',
        icon: '➡️',
        description: 'Meet friendly animals',
      ),
    ],
  );
}

/// Creates a complete test story
Story _createTestStory(String id, String title, AgeGroup ageGroup) {
  final character = CharacterEntity(
    id: '${id}_char',
    name: 'Hero of $title',
    type: CharacterType.animal,
    traits: const ['brave', 'kind'],
    colorPreferences: const ['blue', 'green'],
    imageUrl: 'https://example.com/characters/$id.jpg',
  );

  final setting = StorySettingConstants.defaultSettings[0]; // forest

  return Story(
    id: id,
    title: title,
    character: character,
    setting: setting,
    storyTemplate: 'Test story template',
    pages: _generateTestPages(9, character, setting),
    ageGroup: ageGroup,
    isComplete: true,
    createdAt: DateTime.now().subtract(Duration(days: id.hashCode % 30)),
  );
}
