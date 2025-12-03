import 'package:flutter_test/flutter_test.dart';
import 'package:taletime/core/utils/fallback_content_provider.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/core/theme/app_colors.dart';

void main() {
  group('FallbackContentProvider', () {
    group('getCharacterNames', () {
      test('returns 5 names for animal type', () {
        final names = FallbackContentProvider.getCharacterNames(CharacterType.animal);

        expect(names.length, 5);
        expect(names, contains('Leo the Brave'));
        expect(names, contains('Luna the Wise'));
      });

      test('returns 5 names for mythical type', () {
        final names = FallbackContentProvider.getCharacterNames(CharacterType.mythical);

        expect(names.length, 5);
        expect(names, contains('Sparkle'));
        expect(names, contains('Stardust'));
      });

      test('returns 5 names for fantasy type', () {
        final names = FallbackContentProvider.getCharacterNames(CharacterType.fantasy);

        expect(names.length, 5);
        expect(names, contains('Drago'));
        expect(names, contains('Ember'));
      });

      test('returns 5 names for medieval type', () {
        final names = FallbackContentProvider.getCharacterNames(CharacterType.medieval);

        expect(names.length, 5);
        expect(names, contains('Captain Blackbeard'));
        expect(names, contains('Pirate Pete'));
      });
    });

    group('getStoryText', () {
      test('returns age-appropriate text for young age group - opening page', () {
        final text = FallbackContentProvider.getStoryText(
          AgeGroup.young,
          0,
          characterName: 'Leo',
        );

        expect(text, contains('Leo'));
        expect(text.toLowerCase(), contains('adventure'));
      });

      test('returns age-appropriate text for middle age group - middle page', () {
        final text = FallbackContentProvider.getStoryText(
          AgeGroup.middle,
          4,
          characterName: 'Max',
        );

        expect(text, contains('Max'));
        expect(text, isNotEmpty);
      });

      test('returns age-appropriate text for older age group - final page', () {
        final text = FallbackContentProvider.getStoryText(
          AgeGroup.older,
          8,
          characterName: 'Hero',
        );

        expect(text, contains('Hero'));
        expect(text, isNotEmpty);
        expect(text.length, greaterThan(20));
      });

      test('provides happy ending for final page', () {
        final textYoung = FallbackContentProvider.getStoryText(AgeGroup.young, 8);
        final textMiddle = FallbackContentProvider.getStoryText(AgeGroup.middle, 8);
        final textOlder = FallbackContentProvider.getStoryText(AgeGroup.older, 8);

        expect(textYoung, isNotEmpty);
        expect(textMiddle, isNotEmpty);
        expect(textOlder, isNotEmpty);
        // Verify they are different for each age group
        expect(textYoung, isNot(equals(textMiddle)));
        expect(textMiddle, isNot(equals(textOlder)));
      });

      test('handles missing character name gracefully', () {
        final text = FallbackContentProvider.getStoryText(AgeGroup.young, 0);

        expect(text, contains('hero'));
        expect(text, isNotEmpty);
      });
    });

    group('getEventData', () {
      test('returns appropriate first event for young age group', () {
        final event = FallbackContentProvider.getEventData(
          AgeGroup.young,
          1,
          characterName: 'Leo',
        );

        expect(event.description, contains('Leo'));
        expect(event.choice1Text, isNotEmpty);
        expect(event.choice2Text, isNotEmpty);
        expect(event.choice1Icon, isNotEmpty);
        expect(event.choice2Icon, isNotEmpty);
      });

      test('returns appropriate second event for middle age group', () {
        final event = FallbackContentProvider.getEventData(
          AgeGroup.middle,
          2,
          characterName: 'Max',
        );

        expect(event.description, contains('Max'));
        expect(event.choice1Text, isNotEmpty);
        expect(event.choice2Text, isNotEmpty);
      });

      test('provides different choices for first and second events', () {
        final event1 = FallbackContentProvider.getEventData(AgeGroup.middle, 1);
        final event2 = FallbackContentProvider.getEventData(AgeGroup.middle, 2);

        expect(event1.choice1Text, isNot(equals(event2.choice1Text)));
        expect(event1.description, isNot(equals(event2.description)));
      });

      test('handles missing character name gracefully', () {
        final event = FallbackContentProvider.getEventData(AgeGroup.young, 1);

        expect(event.description, contains('hero'));
        expect(event.choice1Text, isNotEmpty);
      });

      test('includes emoji icons for all choices', () {
        final event = FallbackContentProvider.getEventData(AgeGroup.young, 1);

        expect(event.choice1Icon.length, greaterThan(0));
        expect(event.choice2Icon.length, greaterThan(0));
      });
    });

    group('getFallbackCharacterImage', () {
      test('returns base64 SVG data URI for animal type', () {
        final image = FallbackContentProvider.getFallbackCharacterImage(
          CharacterType.animal,
          ['Blue', 'Yellow'],
        );

        expect(image, startsWith('data:image/svg+xml;base64,'));
        expect(image.length, greaterThan(100));
      });

      test('returns base64 SVG data URI for mythical type', () {
        final image = FallbackContentProvider.getFallbackCharacterImage(
          CharacterType.mythical,
          ['Purple', 'Pink'],
        );

        expect(image, startsWith('data:image/svg+xml;base64,'));
        expect(image.length, greaterThan(100));
      });

      test('returns base64 SVG data URI for fantasy type', () {
        final image = FallbackContentProvider.getFallbackCharacterImage(
          CharacterType.fantasy,
          ['Red', 'Blue'],
        );

        expect(image, startsWith('data:image/svg+xml;base64,'));
        expect(image.length, greaterThan(100));
      });

      test('returns base64 SVG data URI for medieval type', () {
        final image = FallbackContentProvider.getFallbackCharacterImage(
          CharacterType.medieval,
          ['Gray', 'Orange'],
        );

        expect(image, startsWith('data:image/svg+xml;base64,'));
        expect(image.length, greaterThan(100));
      });

      test('handles empty colors list', () {
        final image = FallbackContentProvider.getFallbackCharacterImage(
          CharacterType.animal,
          [],
        );

        expect(image, startsWith('data:image/svg+xml;base64,'));
        expect(image.length, greaterThan(100));
      });

      test('handles single color', () {
        final image = FallbackContentProvider.getFallbackCharacterImage(
          CharacterType.medieval,
          ['Green'],
        );

        expect(image, startsWith('data:image/svg+xml;base64,'));
        expect(image.length, greaterThan(100));
      });
    });

    group('getFallbackSceneImage', () {
      test('returns base64 SVG data URI for forest setting', () {
        final image = FallbackContentProvider.getFallbackSceneImage(
          'Forest',
          AgeGroup.young,
        );

        expect(image, startsWith('data:image/svg+xml;base64,'));
        expect(image.length, greaterThan(100));
      });

      test('returns base64 SVG data URI for castle setting', () {
        final image = FallbackContentProvider.getFallbackSceneImage(
          'Castle',
          AgeGroup.middle,
        );

        expect(image, startsWith('data:image/svg+xml;base64,'));
        expect(image.length, greaterThan(100));
      });

      test('returns base64 SVG data URI for space setting', () {
        final image = FallbackContentProvider.getFallbackSceneImage(
          'Space Station',
          AgeGroup.older,
        );

        expect(image, startsWith('data:image/svg+xml;base64,'));
        expect(image.length, greaterThan(100));
      });

      test('returns base64 SVG data URI for mountain setting', () {
        final image = FallbackContentProvider.getFallbackSceneImage(
          'Mountain',
          AgeGroup.middle,
        );

        expect(image, startsWith('data:image/svg+xml;base64,'));
        expect(image.length, greaterThan(100));
      });

      test('returns generic scene for unknown setting', () {
        final image = FallbackContentProvider.getFallbackSceneImage(
          'Unknown Place',
          AgeGroup.young,
        );

        expect(image, startsWith('data:image/svg+xml;base64,'));
        expect(image.length, greaterThan(100));
      });
    });

    group('Comprehensive fallback scenarios', () {
      test('provides complete fallback content for a full story creation', () {
        // Character names
        final names = FallbackContentProvider.getCharacterNames(CharacterType.animal);
        expect(names, isNotEmpty);

        // Character image
        final characterImage = FallbackContentProvider.getFallbackCharacterImage(
          CharacterType.animal,
          ['Blue', 'Yellow'],
        );
        expect(characterImage, isNotEmpty);

        // Story pages
        for (int i = 0; i < 9; i++) {
          final text = FallbackContentProvider.getStoryText(
            AgeGroup.middle,
            i,
            characterName: names.first,
          );
          expect(text, isNotEmpty);

          final sceneImage = FallbackContentProvider.getFallbackSceneImage(
            'Forest',
            AgeGroup.middle,
          );
          expect(sceneImage, isNotEmpty);
        }

        // Events
        final event1 = FallbackContentProvider.getEventData(
          AgeGroup.middle,
          1,
          characterName: names.first,
        );
        expect(event1.description, isNotEmpty);

        final event2 = FallbackContentProvider.getEventData(
          AgeGroup.middle,
          2,
          characterName: names.first,
        );
        expect(event2.description, isNotEmpty);
      });

      test('fallback content is age-appropriate across all age groups', () {
        for (final ageGroup in AgeGroup.values) {
          // Story text
          final text = FallbackContentProvider.getStoryText(ageGroup, 0);
          expect(text, isNotEmpty);

          // Events
          final event = FallbackContentProvider.getEventData(ageGroup, 1);
          expect(event.description, isNotEmpty);
          expect(event.choice1Text, isNotEmpty);

          // Scene images
          final image = FallbackContentProvider.getFallbackSceneImage('Forest', ageGroup);
          expect(image, isNotEmpty);
        }
      });
    });
  });
}
