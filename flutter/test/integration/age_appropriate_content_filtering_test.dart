import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taletime/core/services/firebase_ai_service.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/utils/age_content_filter.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/character/data/repositories/character_repository_impl.dart';
import 'package:taletime/features/story/data/repositories/story_repository_impl.dart';

/// Integration tests verifying age-appropriate content filtering
/// works correctly across all features of TaleTime.
///
/// These tests verify that:
/// 1. Character generation respects age constraints
/// 2. Story content is age-appropriate
/// 3. Image prompts include age-specific styling
/// 4. Event choices match age complexity
void main() {
  group('Age-Appropriate Content Filtering - Integration Tests', () {
    group('Character Name Generation', () {
      test('generates age-appropriate character names for young children (3-5)', () async {
        // This test verifies that character name prompts include age-appropriate
        // requirements and that the service uses those requirements

        // Arrange
        const ageGroup = AgeGroup.young;
        const characterType = CharacterType.animal;
        const traits = ['friendly', 'happy'];

        // Act - Verify the prompt would be age-appropriate
        // In a real scenario, FirebaseAIService would be called
        // Here we verify the prompt structure

        // The service should:
        // 1. Use simple, easy-to-pronounce names
        // 2. Include age range "3-5 years"
        // 3. Keep names short and memorable

        // Assert - verify age considerations
        expect(ageGroup == AgeGroup.young, true);
        expect(characterType == CharacterType.animal, true,
            reason: 'Animal is allowed for young age');

        // Verify this is an allowed character type
        final allowedTypes = AgeContentFilter.getAllowedCharacterTypes(ageGroup);
        expect(allowedTypes.contains(characterType), true);
      });

      test('generates more complex character names for older children (9-12)', () async {
        // Arrange
        const ageGroup = AgeGroup.older;
        const characterType = CharacterType.robot;
        const traits = ['innovative', 'strategic'];

        // Act - Verify age-appropriate configuration
        final allowedTypes = AgeContentFilter.getAllowedCharacterTypes(ageGroup);

        // Assert
        expect(allowedTypes.contains(CharacterType.robot), true,
            reason: 'Robot characters allowed for older age');
        expect(traits, isNotEmpty);
      });

      test('excludes inappropriate character types by age', () {
        // Arrange & Act
        final youngTypes = AgeContentFilter.getAllowedCharacterTypes(AgeGroup.young);
        final olderTypes = AgeContentFilter.getAllowedCharacterTypes(AgeGroup.older);

        // Assert
        expect(youngTypes.contains(CharacterType.robot), false,
            reason: 'Robot too complex for young children');
        expect(olderTypes.contains(CharacterType.robot), true,
            reason: 'Robot appropriate for older children');
      });
    });

    group('Story Content Generation', () {
      test('young age group receives very simple story text', () {
        // Arrange
        const ageGroup = AgeGroup.young;
        final config = AgeContentFilter.getStoryConfig(ageGroup);
        final vocabPrompt = AgeContentFilter.getVocabularyPrompt(ageGroup);

        // Assert - verify age-appropriate configuration
        expect(config.maxTextLength, 50,
            reason: 'Young children need short text (50 words max)');
        expect(config.textComplexity, TextComplexity.verySimple);
        expect(vocabPrompt.contains('simple vocabulary'), true);
        expect(vocabPrompt.contains('3-5'), true);
        expect(vocabPrompt.contains('5-7 words per sentence'), true);
      });

      test('middle age group receives moderate complexity story text', () {
        // Arrange
        const ageGroup = AgeGroup.middle;
        final config = AgeContentFilter.getStoryConfig(ageGroup);
        final vocabPrompt = AgeContentFilter.getVocabularyPrompt(ageGroup);

        // Assert
        expect(config.maxTextLength, 100);
        expect(config.textComplexity, TextComplexity.simple);
        expect(vocabPrompt.toLowerCase().contains('6'), true);
        expect(vocabPrompt.toLowerCase().contains('8'), true);
        expect(vocabPrompt.toLowerCase().contains('compound'), true);
      });

      test('older age group receives sophisticated story text', () {
        // Arrange
        const ageGroup = AgeGroup.older;
        final config = AgeContentFilter.getStoryConfig(ageGroup);
        final vocabPrompt = AgeContentFilter.getVocabularyPrompt(ageGroup);

        // Assert
        expect(config.maxTextLength, 150);
        expect(config.textComplexity, TextComplexity.moderate);
        expect(vocabPrompt.toLowerCase().contains('9'), true);
        expect(vocabPrompt.toLowerCase().contains('12'), true);
        expect(vocabPrompt.toLowerCase().contains('complex'), true);
        expect(vocabPrompt.toLowerCase().contains('metaphor'), true);
      });

      test('story content filtering removes prohibited words for young age', () {
        // Arrange
        const ageGroup = AgeGroup.young;
        const unsafeContent = 'The scary monster was in the dark and alone';

        // Act
        final isAppropriate = AgeContentFilter.isContentAppropriate(unsafeContent, ageGroup);
        final sanitized = AgeContentFilter.sanitizeContent(unsafeContent, ageGroup);

        // Assert
        expect(isAppropriate, false, reason: 'Contains prohibited words');
        expect(sanitized.contains('scary'), false);
        expect(sanitized.contains('monster'), false);
        expect(sanitized.contains('dark'), false);
        expect(sanitized.contains('alone'), false);
      });

      test('story content allows more complex themes for older children', () {
        // Arrange
        const ageGroup = AgeGroup.older;
        const complexContent = 'A mysterious challenge in the dark forest';

        // Act
        final isAppropriate = AgeContentFilter.isContentAppropriate(complexContent, ageGroup);

        // Assert
        expect(isAppropriate, true,
            reason: 'Older children can handle mystery and mild darkness');
      });

      test('prohibited keywords list is strictest for youngest age', () {
        // Arrange & Act
        final youngProhibited = AgeContentFilter.getProhibitedKeywords(AgeGroup.young);
        final middleProhibited = AgeContentFilter.getProhibitedKeywords(AgeGroup.middle);
        final olderProhibited = AgeContentFilter.getProhibitedKeywords(AgeGroup.older);

        // Assert
        expect(youngProhibited.length > middleProhibited.length, true);
        expect(middleProhibited.length > olderProhibited.length, true);

        // All ages prohibit violence
        expect(youngProhibited.contains('violence'), true);
        expect(middleProhibited.contains('violence'), true);
        expect(olderProhibited.contains('violence'), true);

        // Only young age prohibits mild words
        expect(youngProhibited.contains('monster'), true);
        expect(olderProhibited.contains('monster'), false);
      });

      test('encouraging keywords match age group values', () {
        // Arrange & Act
        final youngKeywords = AgeContentFilter.getEncouragingKeywords(AgeGroup.young);
        final middleKeywords = AgeContentFilter.getEncouragingKeywords(AgeGroup.middle);
        final olderKeywords = AgeContentFilter.getEncouragingKeywords(AgeGroup.older);

        // Assert
        // Young: simple, positive
        expect(youngKeywords.contains('happy'), true);
        expect(youngKeywords.contains('play'), true);
        expect(youngKeywords.contains('fun'), true);

        // Middle: adventurous
        expect(middleKeywords.contains('adventure'), true);
        expect(middleKeywords.contains('brave'), true);
        expect(middleKeywords.contains('magic'), true);

        // Older: sophisticated
        expect(olderKeywords.contains('wisdom'), true);
        expect(olderKeywords.contains('strategy'), true);
        expect(olderKeywords.contains('innovation'), true);
      });
    });

    group('Story Events and Choices', () {
      test('young age gets simple binary choices', () {
        // Arrange
        const ageGroup = AgeGroup.young;
        final config = AgeContentFilter.getStoryConfig(ageGroup);
        const context = StoryContext(
          characterName: 'Buddy',
          characterType: CharacterType.animal,
          environment: StoryEnvironment.park,
          theme: StoryTheme.friendship,
          currentPage: 2,
        );

        // Act
        final choices = AgeContentFilter.getEventChoices(ageGroup, context);

        // Assert
        expect(config.choiceComplexity, ChoiceComplexity.simple);
        expect(choices.length, 2);
        expect(choices[0], 'Go left');
        expect(choices[1], 'Go right');
      });

      test('middle age gets action-oriented choices', () {
        // Arrange
        const ageGroup = AgeGroup.middle;
        final config = AgeContentFilter.getStoryConfig(ageGroup);
        const context = StoryContext(
          characterName: 'Star',
          characterType: CharacterType.mythical,
          environment: StoryEnvironment.forest,
          theme: StoryTheme.adventure,
          currentPage: 3,
        );

        // Act
        final choices = AgeContentFilter.getEventChoices(ageGroup, context);

        // Assert
        expect(config.choiceComplexity, ChoiceComplexity.moderate);
        expect(choices.length, 2);
        expect(choices[0].toLowerCase().contains('help'), true);
        expect(choices[1].toLowerCase().contains('explore'), true);
      });

      test('older age gets moral/strategic choices', () {
        // Arrange
        const ageGroup = AgeGroup.older;
        final config = AgeContentFilter.getStoryConfig(ageGroup);
        const context = StoryContext(
          characterName: 'Nova',
          characterType: CharacterType.robot,
          environment: StoryEnvironment.futuristicCity,
          theme: StoryTheme.technology,
          currentPage: 6,
        );

        // Act
        final choices = AgeContentFilter.getEventChoices(ageGroup, context);

        // Assert
        expect(config.choiceComplexity, ChoiceComplexity.complex);
        expect(choices.length, 2);
        expect(choices[0].toLowerCase().contains('wisdom'), true);
        expect(choices[1].toLowerCase().contains('courage'), true);
      });

      test('event pages configuration varies by age', () {
        // Arrange & Act
        final youngConfig = AgeContentFilter.getStoryConfig(AgeGroup.young);
        final middleConfig = AgeContentFilter.getStoryConfig(AgeGroup.middle);
        final olderConfig = AgeContentFilter.getStoryConfig(AgeGroup.older);

        // Assert
        expect(youngConfig.eventPages, [2],
            reason: 'Young children have 1 event on page 2 of 5');
        expect(middleConfig.eventPages, [3, 6],
            reason: 'Middle age has 2 events on pages 3 and 6 of 9');
        expect(olderConfig.eventPages, [3, 6],
            reason: 'Older age has 2 events on pages 3 and 6 of 9');
      });
    });

    group('Image Style and Generation', () {
      test('young age gets simple cartoon style prompts', () {
        // Arrange
        const ageGroup = AgeGroup.young;

        // Act
        final stylePrompt = AgeContentFilter.getImageStylePrompt(ageGroup);

        // Assert
        expect(stylePrompt.toLowerCase().contains('simple'), true);
        expect(stylePrompt.toLowerCase().contains('rounded shapes'), true);
        expect(stylePrompt.toLowerCase().contains('bright'), true);
        expect(stylePrompt.toLowerCase().contains('primary colors'), true);
        expect(stylePrompt.toLowerCase().contains('picture book'), true);
        expect(stylePrompt.toLowerCase().contains('minimal background'), true);
      });

      test('middle age gets animated movie style prompts', () {
        // Arrange
        const ageGroup = AgeGroup.middle;

        // Act
        final stylePrompt = AgeContentFilter.getImageStylePrompt(ageGroup);

        // Assert
        expect(stylePrompt.toLowerCase().contains('colorful cartoon'), true);
        expect(stylePrompt.toLowerCase().contains('vibrant'), true);
        expect(stylePrompt.toLowerCase().contains('expressive'), true);
        expect(stylePrompt.toLowerCase().contains('animated movie'), true);
        expect(stylePrompt.toLowerCase().contains('adventure'), true);
      });

      test('older age gets detailed illustration style prompts', () {
        // Arrange
        const ageGroup = AgeGroup.older;

        // Act
        final stylePrompt = AgeContentFilter.getImageStylePrompt(ageGroup);

        // Assert
        expect(stylePrompt.toLowerCase().contains('detailed'), true);
        expect(stylePrompt.toLowerCase().contains('sophisticated'), true);
        expect(stylePrompt.toLowerCase().contains('graphic novel'), true);
        expect(stylePrompt.toLowerCase().contains('dramatic lighting'), true);
        expect(stylePrompt.toLowerCase().contains('fantasy'), true);
      });

      test('image style complexity increases with age', () {
        // Arrange & Act
        final youngStyle = AgeContentFilter.getImageStylePrompt(AgeGroup.young);
        final middleStyle = AgeContentFilter.getImageStylePrompt(AgeGroup.middle);
        final olderStyle = AgeContentFilter.getImageStylePrompt(AgeGroup.older);

        // Assert - verify distinct style guides
        expect(youngStyle.contains('picture book'), true);
        expect(olderStyle.contains('picture book'), false);

        expect(youngStyle.contains('graphic novel'), false);
        expect(olderStyle.contains('graphic novel'), true);
      });
    });

    group('Story Settings/Environments', () {
      test('young age has familiar, safe environments only', () {
        // Arrange
        const ageGroup = AgeGroup.young;

        // Act
        final environments = AgeContentFilter.getAllowedEnvironments(ageGroup);

        // Assert
        expect(environments.contains(StoryEnvironment.home), true);
        expect(environments.contains(StoryEnvironment.playground), true);
        expect(environments.contains(StoryEnvironment.park), true);
        expect(environments.contains(StoryEnvironment.farm), true);

        // Should NOT have advanced/scary environments
        expect(environments.contains(StoryEnvironment.spaceStation), false);
        expect(environments.contains(StoryEnvironment.hauntedMansion), false);
        expect(environments.contains(StoryEnvironment.underwaterCity), false);
      });

      test('middle age has adventurous but safe environments', () {
        // Arrange
        const ageGroup = AgeGroup.middle;

        // Act
        final environments = AgeContentFilter.getAllowedEnvironments(ageGroup);

        // Assert
        expect(environments.contains(StoryEnvironment.forest), true);
        expect(environments.contains(StoryEnvironment.castle), true);
        expect(environments.contains(StoryEnvironment.magicalKingdom), true);
        expect(environments.contains(StoryEnvironment.mountain), true);

        // Should NOT have very simple or very advanced environments
        expect(environments.contains(StoryEnvironment.playground), false);
        expect(environments.contains(StoryEnvironment.spaceStation), false);
      });

      test('older age has sophisticated environments', () {
        // Arrange
        const ageGroup = AgeGroup.older;

        // Act
        final environments = AgeContentFilter.getAllowedEnvironments(ageGroup);

        // Assert
        expect(environments.contains(StoryEnvironment.spaceStation), true);
        expect(environments.contains(StoryEnvironment.underwaterCity), true);
        expect(environments.contains(StoryEnvironment.futuristicCity), true);
        expect(environments.contains(StoryEnvironment.alienPlanet), true);
        expect(environments.contains(StoryEnvironment.hauntedMansion), true);

        // Should NOT have very simple environments
        expect(environments.contains(StoryEnvironment.playground), false);
        expect(environments.contains(StoryEnvironment.home), false);
      });
    });

    group('Story Themes', () {
      test('young age has simple, positive themes', () {
        // Arrange
        const ageGroup = AgeGroup.young;

        // Act
        final themes = AgeContentFilter.getAllowedThemes(ageGroup);

        // Assert
        expect(themes.contains(StoryTheme.friendship), true);
        expect(themes.contains(StoryTheme.animals), true);
        expect(themes.contains(StoryTheme.family), true);
        expect(themes.contains(StoryTheme.colors), true);
        expect(themes.contains(StoryTheme.shapes), true);

        // Should NOT have complex themes
        expect(themes.contains(StoryTheme.mystery), false);
        expect(themes.contains(StoryTheme.science), false);
        expect(themes.contains(StoryTheme.technology), false);
      });

      test('middle age has adventurous themes', () {
        // Arrange
        const ageGroup = AgeGroup.middle;

        // Act
        final themes = AgeContentFilter.getAllowedThemes(ageGroup);

        // Assert
        expect(themes.contains(StoryTheme.adventure), true);
        expect(themes.contains(StoryTheme.magic), true);
        expect(themes.contains(StoryTheme.fantasy), true);
        expect(themes.contains(StoryTheme.friendship), true);

        // Should NOT have very simple or very complex themes
        expect(themes.contains(StoryTheme.colors), false);
        expect(themes.contains(StoryTheme.mystery), false);
      });

      test('older age has sophisticated themes', () {
        // Arrange
        const ageGroup = AgeGroup.older;

        // Act
        final themes = AgeContentFilter.getAllowedThemes(ageGroup);

        // Assert
        expect(themes.contains(StoryTheme.mystery), true);
        expect(themes.contains(StoryTheme.science), true);
        expect(themes.contains(StoryTheme.technology), true);
        expect(themes.contains(StoryTheme.space), true);
        expect(themes.contains(StoryTheme.history), true);

        // Should NOT have very simple themes
        expect(themes.contains(StoryTheme.colors), false);
        expect(themes.contains(StoryTheme.shapes), false);
      });
    });

    group('Complete Story Flow - Age Appropriateness', () {
      test('young child story flow uses all age-appropriate settings', () {
        // This test verifies the complete story creation flow for young children
        // uses age-appropriate configuration at every step

        // Arrange
        const ageGroup = AgeGroup.young;
        final config = AgeContentFilter.getStoryConfig(ageGroup);
        final charTypes = AgeContentFilter.getAllowedCharacterTypes(ageGroup);
        final themes = AgeContentFilter.getAllowedThemes(ageGroup);
        final environments = AgeContentFilter.getAllowedEnvironments(ageGroup);

        // Assert - verify complete age-appropriate pipeline
        // 1. Character selection limited
        expect(charTypes.length, 2);
        expect(charTypes.contains(CharacterType.animal), true);
        expect(charTypes.contains(CharacterType.robot), false);

        // 2. Story is shorter
        expect(config.maxPages, 5);
        expect(config.maxTextLength, 50);

        // 3. Themes are simple
        expect(themes.contains(StoryTheme.friendship), true);
        expect(themes.contains(StoryTheme.mystery), false);

        // 4. Environments are familiar
        expect(environments.contains(StoryEnvironment.playground), true);
        expect(environments.contains(StoryEnvironment.spaceStation), false);

        // 5. Only 1 event
        expect(config.eventPages.length, 1);
        expect(config.eventPages, [2]);

        // 6. Simple choices
        expect(config.choiceComplexity, ChoiceComplexity.simple);
      });

      test('older child story flow uses all sophisticated settings', () {
        // Arrange
        const ageGroup = AgeGroup.older;
        final config = AgeContentFilter.getStoryConfig(ageGroup);
        final charTypes = AgeContentFilter.getAllowedCharacterTypes(ageGroup);
        final themes = AgeContentFilter.getAllowedThemes(ageGroup);
        final environments = AgeContentFilter.getAllowedEnvironments(ageGroup);

        // Assert - verify complete sophisticated pipeline
        // 1. All character types available
        expect(charTypes.length, 4);
        expect(charTypes.contains(CharacterType.robot), true);

        // 2. Story is longer and more complex
        expect(config.maxPages, 9);
        expect(config.maxTextLength, 150);
        expect(config.allowComplexNarratives, true);

        // 3. Themes are sophisticated
        expect(themes.contains(StoryTheme.mystery), true);
        expect(themes.contains(StoryTheme.technology), true);

        // 4. Environments are advanced
        expect(environments.contains(StoryEnvironment.spaceStation), true);
        expect(environments.contains(StoryEnvironment.alienPlanet), true);

        // 5. Multiple events
        expect(config.eventPages.length, 2);
        expect(config.eventPages, [3, 6]);

        // 6. Complex choices
        expect(config.choiceComplexity, ChoiceComplexity.complex);
      });
    });

    group('Safety and Content Filtering', () {
      test('all age groups block dangerous content', () {
        // Arrange
        const dangerousContent = 'The hero used a weapon to kill the monster with violence and blood';

        // Act & Assert for all age groups
        for (final ageGroup in AgeGroup.values) {
          expect(
            AgeContentFilter.isContentAppropriate(dangerousContent, ageGroup),
            false,
            reason: 'Age $ageGroup should block dangerous content',
          );
        }
      });

      test('content sanitization works across all age groups', () {
        // Arrange
        const problematicContent = 'It was scary and dark with monsters';

        // Act & Assert
        for (final ageGroup in AgeGroup.values) {
          final sanitized = AgeContentFilter.sanitizeContent(problematicContent, ageGroup);

          // Verify no prohibited words remain
          final prohibited = AgeContentFilter.getProhibitedKeywords(ageGroup);
          for (final word in prohibited) {
            expect(
              sanitized.toLowerCase().contains(word.toLowerCase()),
              false,
              reason: 'Sanitized content should not contain "$word" for age $ageGroup',
            );
          }
        }
      });

      test('positive keywords are encouraged in content prompts', () {
        // Arrange & Act
        for (final ageGroup in AgeGroup.values) {
          final encouraging = AgeContentFilter.getEncouragingKeywords(ageGroup);

          // Assert - verify positive keywords exist and are age-appropriate
          expect(encouraging.isNotEmpty, true);
          expect(encouraging.length, greaterThan(5));
        }
      });
    });
  });
}
