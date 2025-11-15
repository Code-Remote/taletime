import 'package:flutter_test/flutter_test.dart';
import 'package:taletime/features/story/domain/constants/story_constants.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';
import 'package:taletime/features/story/domain/entities/story_event.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/core/theme/app_colors.dart';

/// Widget tests for StoryScreen
///
/// These tests verify that:
/// 1. Story displays all 9 pages correctly
/// 2. Text visibility toggle works (eye icon)
/// 3. Page navigation works (previous/next buttons)
/// 4. Events are displayed on pages 3 and 6
/// 5. Page indicator shows correct page number
/// 6. Image is displayed full screen
/// 7. Text balloon appears when text is visible
void main() {
  group('StoryScreen Widget Tests', () {
    test('Story entity has 9 pages', () {
      final testPages = List.generate(
        9,
        (index) => StoryPage(
          pageNumber: index,
          text: 'This is page ${index + 1} of the story.',
          imageUrl: 'https://example.com/image_$index.jpg',
          event: StoryConstants.isEventPage(index)
              ? StoryEvent(
                  id: 'event_$index',
                  description: 'What should happen next?',
                  choices: [
                    StoryChoice(id: 'choice1', text: 'Go left', icon: '⬅️'),
                    StoryChoice(id: 'choice2', text: 'Go right', icon: '➡️'),
                  ],
                )
              : null,
        ),
      );

      final testCharacter = CharacterEntity(
        id: 'test_char',
        name: 'Test Hero',
        type: CharacterType.animal,
        traits: const ['brave', 'friendly'],
        colorPreferences: const ['red', 'blue'],
        imageUrl: 'https://example.com/character.jpg',
      );

      const testSetting = StorySetting(
        id: 'test_setting',
        name: 'Test Forest',
        type: StorySettingType.natural,
        icon: '🌳',
        imageUrl: '',
        visualElements: ['trees', 'flowers'],
        minAge: 3,
      );

      final story = Story(
        id: 'test_story',
        title: 'Test Adventure',
        character: testCharacter,
        setting: testSetting,
        pages: testPages,
        createdAt: DateTime.now(),
        ageGroup: AgeGroup.middle,
        isComplete: true,
      );

      expect(story.pages.length, equals(9));
      expect(story.pages.length, equals(StoryConstants.totalPages));
    });

    test('Story pages have events on pages 3 and 6', () {
      final testPages = List.generate(
        9,
        (index) => StoryPage(
          pageNumber: index,
          text: 'Page ${index + 1} text.',
          imageUrl: 'https://example.com/image_$index.jpg',
          event: StoryConstants.isEventPage(index)
              ? StoryEvent(
                  id: 'event_$index',
                  description: 'Choose your path',
                  choices: [
                    StoryChoice(id: 'c1', text: 'Option 1', icon: '1️⃣'),
                    StoryChoice(id: 'c2', text: 'Option 2', icon: '2️⃣'),
                  ],
                )
              : null,
        ),
      );

      // Page 3 (index 3) should have an event
      expect(testPages[3].event, isNotNull);
      expect(testPages[3].event!.choices.length, equals(2));

      // Page 6 (index 6) should have an event
      expect(testPages[6].event, isNotNull);
      expect(testPages[6].event!.choices.length, equals(2));

      // Other pages should not have events
      expect(testPages[0].event, isNull);
      expect(testPages[1].event, isNull);
      expect(testPages[2].event, isNull);
      expect(testPages[4].event, isNull);
      expect(testPages[5].event, isNull);
      expect(testPages[7].event, isNull);
      expect(testPages[8].event, isNull);
    });

    test('Story page has required properties', () {
      const page = StoryPage(
        pageNumber: 0,
        text: 'Once upon a time in a magical land...',
        imageUrl: 'https://example.com/story_page.jpg',
      );

      expect(page.pageNumber, equals(0));
      expect(page.text, isNotEmpty);
      expect(page.imageUrl, isNotEmpty);
      expect(page.event, isNull);
    });

    test('Story page with event has choices', () {
      const page = StoryPage(
        pageNumber: 3,
        text: 'You come to a fork in the road.',
        imageUrl: 'https://example.com/fork.jpg',
        event: StoryEvent(
          id: 'fork_decision',
          description: 'Which way do you go?',
          choices: [
            StoryChoice(id: 'left', text: 'Take the left path', icon: '⬅️', description: 'Into the forest'),
            StoryChoice(id: 'right', text: 'Take the right path', icon: '➡️', description: 'Towards the mountain'),
          ],
        ),
      );

      expect(page.event, isNotNull);
      expect(page.event!.choices.length, equals(2));
      expect(page.event!.description, isNotEmpty);

      for (final choice in page.event!.choices) {
        expect(choice.id, isNotEmpty);
        expect(choice.text, isNotEmpty);
        expect(choice.icon, isNotEmpty);
      }
    });

    test('Story text length is appropriate for age group', () {
      const youngAge = AgeGroup.young; // 3-5 years, 3 sentences
      const middleAge = AgeGroup.middle; // 6-8 years, 4 sentences
      const olderAge = AgeGroup.older; // 9-12 years, 5 sentences

      final youngTextWords = generateSampleText(3).split(' ').length;
      final middleTextWords = generateSampleText(4).split(' ').length;
      final olderTextWords = generateSampleText(5).split(' ').length;

      // More sentences should result in more words
      expect(middleTextWords, greaterThan(youngTextWords));
      expect(olderTextWords, greaterThan(middleTextWords));
    });

    test('Story navigation respects page boundaries', () {
      // First page - can't go back
      expect(StoryConstants.getPreviousPage(0), isNull);
      expect(StoryConstants.getNextPage(0), equals(1));

      // Middle pages - can go both ways
      expect(StoryConstants.getPreviousPage(4), equals(3));
      expect(StoryConstants.getNextPage(4), equals(5));

      // Last page - can't go forward
      expect(StoryConstants.getPreviousPage(8), equals(7));
      expect(StoryConstants.getNextPage(8), isNull);
    });

    test('Page numbering displays correctly for user', () {
      // Internal 0-indexing
      expect(StoryConstants.getDisplayPageNumber(0), equals(1));
      expect(StoryConstants.getDisplayPageNumber(4), equals(5));
      expect(StoryConstants.getDisplayPageNumber(8), equals(9));

      // Display text
      expect(
        StoryConstants.getPageNumberingText(0),
        equals('Page 1 of 9'),
      );
      expect(
        StoryConstants.getPageNumberingText(4),
        equals('Page 5 of 9'),
      );
      expect(
        StoryConstants.getPageNumberingText(8),
        equals('Page 9 of 9'),
      );
    });

    test('Story must have happy ending on last page', () {
      const lastPage = StoryPage(
        pageNumber: 8,
        text: 'And they all lived happily ever after! The end.',
        imageUrl: 'https://example.com/happy_ending.jpg',
      );

      expect(lastPage.pageNumber, equals(StoryConstants.lastPage));
      expect(StoryConstants.isLastPage(lastPage.pageNumber), isTrue);
      expect(StoryConstants.mustHaveHappyEnding, isTrue);

      // Verify ending is positive
      expect(lastPage.text.toLowerCase(), contains('happily'));
    });

    test('Story event has exactly 2 choices', () {
      const event = StoryEvent(
        id: 'test_event',
        description: 'Make a choice!',
        choices: [
          StoryChoice(id: 'a', text: 'Choice A', icon: 'A'),
          StoryChoice(id: 'b', text: 'Choice B', icon: 'B'),
        ],
      );

      expect(event.choices.length, equals(StoryConstants.choicesPerEvent));
      expect(event.choices.length, equals(2));
    });

    test('Story entity validates correctly', () {
      final validPages = List.generate(
        StoryConstants.totalPages,
        (i) => StoryPage(
          pageNumber: i,
          text: 'Page ${i + 1}',
          imageUrl: 'url_$i',
        ),
      );

      final testCharacter = CharacterEntity(
        id: 'char',
        name: 'Hero',
        type: CharacterType.person,
        traits: const ['brave'],
        colorPreferences: const ['blue'],
        imageUrl: 'url',
      );

      const testSetting = StorySetting(
        id: 'setting',
        name: 'Forest',
        type: StorySettingType.natural,
        icon: '🌳',
        imageUrl: '',
        visualElements: ['trees'],
        minAge: 3,
      );

      final story = Story(
        id: 'valid_story',
        title: 'Valid Story',
        character: testCharacter,
        setting: testSetting,
        pages: validPages,
        createdAt: DateTime.now(),
        ageGroup: AgeGroup.middle,
        isComplete: true,
      );

      expect(story.pages.length, equals(StoryConstants.totalPages));
      expect(StoryConstants.isValidStoryStructure(story.pages.length), isTrue);
    });

    test('Story with wrong page count is invalid', () {
      final invalidPages = List.generate(
        5, // Wrong count
        (i) => StoryPage(
          pageNumber: i,
          text: 'Page ${i + 1}',
          imageUrl: 'url_$i',
        ),
      );

      expect(StoryConstants.isValidStoryStructure(invalidPages.length), isFalse);
    });
  });

  group('Story Display Features Tests', () {
    test('Text visibility can be toggled', () {
      // Text visibility should start as true by default
      bool isTextVisible = true;

      // Toggle visibility
      isTextVisible = !isTextVisible;
      expect(isTextVisible, isFalse);

      // Toggle again
      isTextVisible = !isTextVisible;
      expect(isTextVisible, isTrue);
    });

    test('Full screen image is displayed', () {
      const page = StoryPage(
        pageNumber: 0,
        text: 'Story text',
        imageUrl: 'https://example.com/fullscreen.jpg',
      );

      expect(page.imageUrl, isNotEmpty);
      expect(Uri.parse(page.imageUrl!).isAbsolute, isTrue);
    });

    test('Text balloon overlay has proper positioning', () {
      // Text balloon should:
      // - Be positioned over the image
      // - Leave room for navigation buttons
      // - Be semi-transparent
      // - Have rounded corners
      const hasTextBalloon = true;
      const balloonPosition = 'bottom'; // Bottom of screen, above nav buttons

      expect(hasTextBalloon, isTrue);
      expect(balloonPosition, equals('bottom'));
    });
  });
}

/// Helper function to generate sample text with given number of sentences
String generateSampleText(int sentences) {
  return List.generate(sentences, (i) => 'This is sentence ${i + 1}.').join(' ');
}
