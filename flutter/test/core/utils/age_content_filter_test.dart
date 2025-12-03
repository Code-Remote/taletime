import 'package:flutter_test/flutter_test.dart';
import 'package:taletime/core/utils/age_content_filter.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';

/// Comprehensive tests for age-appropriate content filtering
///
/// Verifies that all content filtering mechanisms work correctly
/// across the three age groups: 3-5, 6-8, and 9-12 years.
void main() {
  group('AgeContentFilter - Story Configuration', () {
    test('young age group (3-5) has appropriate story configuration', () {
      // Arrange
      const ageGroup = AgeGroup.young;

      // Act
      final config = AgeContentFilter.getStoryConfig(ageGroup);

      // Assert
      expect(config.maxPages, 5, reason: 'Young children need shorter stories');
      expect(config.maxTextLength, 50, reason: 'Young children need less text');
      expect(config.eventPages, [2], reason: 'Only 1 choice point for young children');
      expect(config.choiceComplexity, ChoiceComplexity.simple);
      expect(config.allowComplexNarratives, false);
      expect(config.characterGridSize, 4, reason: 'Fewer character options for young children');
      expect(config.textComplexity, TextComplexity.verySimple);
    });

    test('middle age group (6-8) has appropriate story configuration', () {
      // Arrange
      const ageGroup = AgeGroup.middle;

      // Act
      final config = AgeContentFilter.getStoryConfig(ageGroup);

      // Assert
      expect(config.maxPages, 9, reason: 'Full story length for middle age');
      expect(config.maxTextLength, 100);
      expect(config.eventPages, [3, 6], reason: '2 choice points on pages 3 and 6');
      expect(config.choiceComplexity, ChoiceComplexity.moderate);
      expect(config.allowComplexNarratives, false);
      expect(config.characterGridSize, 6);
      expect(config.textComplexity, TextComplexity.simple);
    });

    test('older age group (9-12) has appropriate story configuration', () {
      // Arrange
      const ageGroup = AgeGroup.older;

      // Act
      final config = AgeContentFilter.getStoryConfig(ageGroup);

      // Assert
      expect(config.maxPages, 9, reason: 'Full story length for older children');
      expect(config.maxTextLength, 150, reason: 'Longer text for older readers');
      expect(config.eventPages, [3, 6], reason: '2 choice points on pages 3 and 6');
      expect(config.choiceComplexity, ChoiceComplexity.complex);
      expect(config.allowComplexNarratives, true, reason: 'Allow complex narratives for older children');
      expect(config.characterGridSize, 8, reason: 'More character options for older children');
      expect(config.textComplexity, TextComplexity.moderate);
    });

    test('story configuration increases in complexity with age', () {
      // Arrange
      final youngConfig = AgeContentFilter.getStoryConfig(AgeGroup.young);
      final middleConfig = AgeContentFilter.getStoryConfig(AgeGroup.middle);
      final olderConfig = AgeContentFilter.getStoryConfig(AgeGroup.older);

      // Assert - progressive complexity
      expect(youngConfig.maxTextLength < middleConfig.maxTextLength, true);
      expect(middleConfig.maxTextLength < olderConfig.maxTextLength, true);

      expect(youngConfig.characterGridSize < middleConfig.characterGridSize, true);
      expect(middleConfig.characterGridSize < olderConfig.characterGridSize, true);

      expect(youngConfig.eventPages.length < middleConfig.eventPages.length, true);
    });
  });

  group('AgeContentFilter - Story Themes', () {
    test('young age group has age-appropriate themes', () {
      // Arrange
      const ageGroup = AgeGroup.young;

      // Act
      final themes = AgeContentFilter.getAllowedThemes(ageGroup);

      // Assert
      expect(themes.contains(StoryTheme.friendship), true, reason: 'Friendship is appropriate for young children');
      expect(themes.contains(StoryTheme.animals), true);
      expect(themes.contains(StoryTheme.family), true);
      expect(themes.contains(StoryTheme.colors), true);
      expect(themes.contains(StoryTheme.shapes), true);
      expect(themes.contains(StoryTheme.nature), true);

      // Should NOT contain complex themes
      expect(themes.contains(StoryTheme.mystery), false, reason: 'Mystery too complex for young children');
      expect(themes.contains(StoryTheme.science), false);
      expect(themes.contains(StoryTheme.technology), false);
    });

    test('middle age group has balanced themes', () {
      // Arrange
      const ageGroup = AgeGroup.middle;

      // Act
      final themes = AgeContentFilter.getAllowedThemes(ageGroup);

      // Assert
      expect(themes.contains(StoryTheme.adventure), true);
      expect(themes.contains(StoryTheme.magic), true);
      expect(themes.contains(StoryTheme.fantasy), true);
      expect(themes.contains(StoryTheme.friendship), true);

      // Should NOT contain advanced themes
      expect(themes.contains(StoryTheme.mystery), false);
      expect(themes.contains(StoryTheme.science), false);
    });

    test('older age group has sophisticated themes', () {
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

      // Should NOT contain very simple themes
      expect(themes.contains(StoryTheme.colors), false, reason: 'Colors theme too simple for older children');
      expect(themes.contains(StoryTheme.shapes), false);
    });

    test('theme complexity increases with age', () {
      // Arrange & Act
      final youngThemes = AgeContentFilter.getAllowedThemes(AgeGroup.young);
      final middleThemes = AgeContentFilter.getAllowedThemes(AgeGroup.middle);
      final olderThemes = AgeContentFilter.getAllowedThemes(AgeGroup.older);

      // Assert
      expect(youngThemes.length, greaterThan(0));
      expect(middleThemes.length, greaterThan(youngThemes.length));
      expect(olderThemes.length, greaterThan(0));
    });
  });

  group('AgeContentFilter - Character Types', () {
    test('young age group has limited character types', () {
      // Arrange
      const ageGroup = AgeGroup.young;

      // Act
      final types = AgeContentFilter.getAllowedCharacterTypes(ageGroup);

      // Assert
      expect(types.contains(CharacterType.animal), true);
      expect(types.contains(CharacterType.fantasy), true);
      expect(types.contains(CharacterType.mythical), false, reason: 'Mythical too complex for young children');
      expect(types.contains(CharacterType.medieval), false);
      expect(types.length, 2);
    });

    test('middle age group includes mythical characters', () {
      // Arrange
      const ageGroup = AgeGroup.middle;

      // Act
      final types = AgeContentFilter.getAllowedCharacterTypes(ageGroup);

      // Assert
      expect(types.contains(CharacterType.animal), true);
      expect(types.contains(CharacterType.fantasy), true);
      expect(types.contains(CharacterType.mythical), true);
      expect(types.contains(CharacterType.medieval), false, reason: 'Medieval not yet for middle age');
      expect(types.length, 3);
    });

    test('older age group has all character types', () {
      // Arrange
      const ageGroup = AgeGroup.older;

      // Act
      final types = AgeContentFilter.getAllowedCharacterTypes(ageGroup);

      // Assert
      expect(types.contains(CharacterType.animal), true);
      expect(types.contains(CharacterType.fantasy), true);
      expect(types.contains(CharacterType.mythical), true);
      expect(types.contains(CharacterType.medieval), true);
      expect(types.length, 4);
    });

    test('character type options increase with age', () {
      // Arrange & Act
      final youngTypes = AgeContentFilter.getAllowedCharacterTypes(AgeGroup.young);
      final middleTypes = AgeContentFilter.getAllowedCharacterTypes(AgeGroup.middle);
      final olderTypes = AgeContentFilter.getAllowedCharacterTypes(AgeGroup.older);

      // Assert
      expect(youngTypes.length < middleTypes.length, true);
      expect(middleTypes.length < olderTypes.length, true);
    });
  });

  group('AgeContentFilter - Story Environments', () {
    test('young age group has familiar, safe environments', () {
      // Arrange
      const ageGroup = AgeGroup.young;

      // Act
      final environments = AgeContentFilter.getAllowedEnvironments(ageGroup);

      // Assert
      expect(environments.contains(StoryEnvironment.home), true);
      expect(environments.contains(StoryEnvironment.playground), true);
      expect(environments.contains(StoryEnvironment.park), true);
      expect(environments.contains(StoryEnvironment.farm), true);
      expect(environments.contains(StoryEnvironment.beach), true);

      // Should NOT contain complex/scary environments
      expect(environments.contains(StoryEnvironment.hauntedMansion), false);
      expect(environments.contains(StoryEnvironment.spaceStation), false);
    });

    test('middle age group has adventurous environments', () {
      // Arrange
      const ageGroup = AgeGroup.middle;

      // Act
      final environments = AgeContentFilter.getAllowedEnvironments(ageGroup);

      // Assert
      expect(environments.contains(StoryEnvironment.forest), true);
      expect(environments.contains(StoryEnvironment.castle), true);
      expect(environments.contains(StoryEnvironment.magicalKingdom), true);
      expect(environments.contains(StoryEnvironment.mountain), true);

      // Should NOT contain very advanced environments
      expect(environments.contains(StoryEnvironment.spaceStation), false);
      expect(environments.contains(StoryEnvironment.hauntedMansion), false);
    });

    test('older age group has sophisticated environments', () {
      // Arrange
      const ageGroup = AgeGroup.older;

      // Act
      final environments = AgeContentFilter.getAllowedEnvironments(ageGroup);

      // Assert
      expect(environments.contains(StoryEnvironment.spaceStation), true);
      expect(environments.contains(StoryEnvironment.underwaterCity), true);
      expect(environments.contains(StoryEnvironment.futuristicCity), true);
      expect(environments.contains(StoryEnvironment.hauntedMansion), true);
      expect(environments.contains(StoryEnvironment.alienPlanet), true);

      // Should NOT contain very simple environments
      expect(environments.contains(StoryEnvironment.playground), false);
      expect(environments.contains(StoryEnvironment.home), false);
    });

    test('environment complexity increases with age', () {
      // Arrange & Act
      final youngEnvs = AgeContentFilter.getAllowedEnvironments(AgeGroup.young);
      final middleEnvs = AgeContentFilter.getAllowedEnvironments(AgeGroup.middle);
      final olderEnvs = AgeContentFilter.getAllowedEnvironments(AgeGroup.older);

      // Assert
      expect(youngEnvs.length, greaterThan(0));
      expect(middleEnvs.length, greaterThan(0));
      expect(olderEnvs.length, greaterThan(0));

      // No overlap between age groups (distinct environments)
      final youngEnvSet = youngEnvs.toSet();
      final olderEnvSet = olderEnvs.toSet();
      expect(youngEnvSet.intersection(olderEnvSet).isEmpty, true,
          reason: 'Young and older environments should be distinct');
    });
  });

  group('AgeContentFilter - Prohibited Keywords', () {
    test('all age groups prohibit dangerous content', () {
      // Arrange & Act
      final youngProhibited = AgeContentFilter.getProhibitedKeywords(AgeGroup.young);
      final middleProhibited = AgeContentFilter.getProhibitedKeywords(AgeGroup.middle);
      final olderProhibited = AgeContentFilter.getProhibitedKeywords(AgeGroup.older);

      // Assert - all should prohibit base dangerous words
      final commonDangerous = ['death', 'kill', 'murder', 'blood', 'violence', 'weapon', 'gun'];
      for (final word in commonDangerous) {
        expect(youngProhibited.contains(word), true, reason: 'Young should prohibit: $word');
        expect(middleProhibited.contains(word), true, reason: 'Middle should prohibit: $word');
        expect(olderProhibited.contains(word), true, reason: 'Older should prohibit: $word');
      }
    });

    test('young age group has most strict prohibitions', () {
      // Arrange
      const ageGroup = AgeGroup.young;

      // Act
      final prohibited = AgeContentFilter.getProhibitedKeywords(ageGroup);

      // Assert - young children have additional prohibitions
      expect(prohibited.contains('monster'), true);
      expect(prohibited.contains('dark'), true);
      expect(prohibited.contains('alone'), true);
      expect(prohibited.contains('lost'), true);
      expect(prohibited.contains('abandoned'), true);
      expect(prohibited.length, greaterThan(15), reason: 'Young age should have many prohibitions');
    });

    test('middle age group has moderate prohibitions', () {
      // Arrange
      const ageGroup = AgeGroup.middle;

      // Act
      final prohibited = AgeContentFilter.getProhibitedKeywords(ageGroup);

      // Assert
      expect(prohibited.contains('gore'), true);
      expect(prohibited.contains('torture'), true);
      expect(prohibited.contains('abuse'), true);

      // Should NOT have overly protective words
      expect(prohibited.contains('dark'), false, reason: 'Middle age can handle mild darkness');
      expect(prohibited.contains('monster'), false);
    });

    test('older age group has fewest prohibitions', () {
      // Arrange
      const ageGroup = AgeGroup.older;

      // Act
      final prohibited = AgeContentFilter.getProhibitedKeywords(ageGroup);

      // Assert
      expect(prohibited.length, lessThan(
        AgeContentFilter.getProhibitedKeywords(AgeGroup.young).length
      ), reason: 'Older age should have fewer prohibitions than young');

      // Should still prohibit core dangerous content
      expect(prohibited.contains('death'), true);
      expect(prohibited.contains('violence'), true);

      // But allow more complex themes
      expect(prohibited.contains('dark'), false);
      expect(prohibited.contains('monster'), false);
    });

    test('prohibition strictness decreases with age', () {
      // Arrange & Act
      final youngCount = AgeContentFilter.getProhibitedKeywords(AgeGroup.young).length;
      final middleCount = AgeContentFilter.getProhibitedKeywords(AgeGroup.middle).length;
      final olderCount = AgeContentFilter.getProhibitedKeywords(AgeGroup.older).length;

      // Assert
      expect(youngCount > middleCount, true);
      expect(middleCount > olderCount, true);
    });
  });

  group('AgeContentFilter - Encouraging Keywords', () {
    test('young age group has simple, positive keywords', () {
      // Arrange
      const ageGroup = AgeGroup.young;

      // Act
      final keywords = AgeContentFilter.getEncouragingKeywords(ageGroup);

      // Assert
      expect(keywords.contains('friendly'), true);
      expect(keywords.contains('happy'), true);
      expect(keywords.contains('fun'), true);
      expect(keywords.contains('play'), true);
      expect(keywords.contains('love'), true);
      expect(keywords.contains('safe'), true);
      expect(keywords.contains('colorful'), true);
    });

    test('middle age group has adventurous keywords', () {
      // Arrange
      const ageGroup = AgeGroup.middle;

      // Act
      final keywords = AgeContentFilter.getEncouragingKeywords(ageGroup);

      // Assert
      expect(keywords.contains('brave'), true);
      expect(keywords.contains('adventure'), true);
      expect(keywords.contains('discover'), true);
      expect(keywords.contains('friendship'), true);
      expect(keywords.contains('magic'), true);
      expect(keywords.contains('creative'), true);
    });

    test('older age group has sophisticated keywords', () {
      // Arrange
      const ageGroup = AgeGroup.older;

      // Act
      final keywords = AgeContentFilter.getEncouragingKeywords(ageGroup);

      // Assert
      expect(keywords.contains('challenge'), true);
      expect(keywords.contains('mystery'), true);
      expect(keywords.contains('solve'), true);
      expect(keywords.contains('wisdom'), true);
      expect(keywords.contains('innovation'), true);
      expect(keywords.contains('perseverance'), true);
    });

    test('encouraging keyword complexity increases with age', () {
      // Arrange & Act
      final youngKeywords = AgeContentFilter.getEncouragingKeywords(AgeGroup.young);
      final middleKeywords = AgeContentFilter.getEncouragingKeywords(AgeGroup.middle);
      final olderKeywords = AgeContentFilter.getEncouragingKeywords(AgeGroup.older);

      // Assert - verify distinct keywords per age group
      expect(youngKeywords.contains('play'), true);
      expect(middleKeywords.contains('play'), false);
      expect(olderKeywords.contains('play'), false);

      expect(youngKeywords.contains('perseverance'), false);
      expect(olderKeywords.contains('perseverance'), true);
    });
  });

  group('AgeContentFilter - Vocabulary Prompts', () {
    test('young age group has simple vocabulary requirements', () {
      // Arrange
      const ageGroup = AgeGroup.young;

      // Act
      final prompt = AgeContentFilter.getVocabularyPrompt(ageGroup);

      // Assert
      expect(prompt.toLowerCase().contains('simple'), true);
      expect(prompt.toLowerCase().contains('3-5'), true);
      expect(prompt.toLowerCase().contains('short'), true);
      expect(prompt.toLowerCase().contains('5-7 words'), true);
    });

    test('middle age group has moderate vocabulary requirements', () {
      // Arrange
      const ageGroup = AgeGroup.middle;

      // Act
      final prompt = AgeContentFilter.getVocabularyPrompt(ageGroup);

      // Assert
      expect(prompt.toLowerCase().contains('6-8'), true);
      expect(prompt.toLowerCase().contains('compound sentences'), true);
      expect(prompt.toLowerCase().contains('10-12 words'), true);
    });

    test('older age group has advanced vocabulary requirements', () {
      // Arrange
      const ageGroup = AgeGroup.older;

      // Act
      final prompt = AgeContentFilter.getVocabularyPrompt(ageGroup);

      // Assert
      expect(prompt.toLowerCase().contains('9-12'), true);
      expect(prompt.toLowerCase().contains('varied vocabulary'), true);
      expect(prompt.toLowerCase().contains('complex'), true);
      expect(prompt.toLowerCase().contains('metaphors'), true);
      expect(prompt.toLowerCase().contains('15-18 words'), true);
    });
  });

  group('AgeContentFilter - Image Style Prompts', () {
    test('young age group has simple cartoon style', () {
      // Arrange
      const ageGroup = AgeGroup.young;

      // Act
      final prompt = AgeContentFilter.getImageStylePrompt(ageGroup);

      // Assert
      expect(prompt.toLowerCase().contains('simple'), true);
      expect(prompt.toLowerCase().contains('rounded'), true);
      expect(prompt.toLowerCase().contains('bright'), true);
      expect(prompt.toLowerCase().contains('primary colors'), true);
      expect(prompt.toLowerCase().contains('picture book'), true);
    });

    test('middle age group has animated movie style', () {
      // Arrange
      const ageGroup = AgeGroup.middle;

      // Act
      final prompt = AgeContentFilter.getImageStylePrompt(ageGroup);

      // Assert
      expect(prompt.toLowerCase().contains('animated'), true);
      expect(prompt.toLowerCase().contains('vibrant'), true);
      expect(prompt.toLowerCase().contains('expressive'), true);
      expect(prompt.toLowerCase().contains('adventure'), true);
    });

    test('older age group has detailed illustration style', () {
      // Arrange
      const ageGroup = AgeGroup.older;

      // Act
      final prompt = AgeContentFilter.getImageStylePrompt(ageGroup);

      // Assert
      expect(prompt.toLowerCase().contains('detailed'), true);
      expect(prompt.toLowerCase().contains('sophisticated'), true);
      expect(prompt.toLowerCase().contains('graphic novel'), true);
      expect(prompt.toLowerCase().contains('dramatic lighting'), true);
    });
  });

  group('AgeContentFilter - Content Validation', () {
    test('isContentAppropriate detects prohibited words for young age', () {
      // Arrange
      const ageGroup = AgeGroup.young;

      // Act & Assert
      expect(
        AgeContentFilter.isContentAppropriate('A happy story', ageGroup),
        true,
      );
      expect(
        AgeContentFilter.isContentAppropriate('A scary monster appears', ageGroup),
        false,
        reason: 'Should detect "scary" and "monster"',
      );
      expect(
        AgeContentFilter.isContentAppropriate('The hero fights with a weapon', ageGroup),
        false,
        reason: 'Should detect "weapon"',
      );
      expect(
        AgeContentFilter.isContentAppropriate('They were alone in the dark', ageGroup),
        false,
        reason: 'Should detect "alone" and "dark"',
      );
    });

    test('isContentAppropriate is less strict for older age', () {
      // Arrange
      const ageGroup = AgeGroup.older;

      // Act & Assert
      expect(
        AgeContentFilter.isContentAppropriate('A mysterious creature in the dark', ageGroup),
        true,
        reason: 'Older age allows "dark" and mild mystery',
      );
      expect(
        AgeContentFilter.isContentAppropriate('The hero faces danger bravely', ageGroup),
        true,
        reason: 'Older age allows "danger" in positive context',
      );
      expect(
        AgeContentFilter.isContentAppropriate('Violence and blood everywhere', ageGroup),
        false,
        reason: 'Still prohibits explicit violence',
      );
    });

    test('sanitizeContent replaces prohibited words with safe alternatives', () {
      // Arrange
      const ageGroup = AgeGroup.young;

      // Act
      final sanitized = AgeContentFilter.sanitizeContent(
        'It was scary and dark, the monster looked dangerous',
        ageGroup,
      );

      // Assert
      expect(sanitized.contains('scary'), false);
      expect(sanitized.contains('dark'), false);
      expect(sanitized.contains('monster'), false);
      expect(sanitized.contains('dangerous'), false);
      expect(sanitized, isNot(equals('')), reason: 'Should not return empty string');
    });

    test('sanitizeContent preserves safe content', () {
      // Arrange
      const ageGroup = AgeGroup.middle;
      const safeText = 'The brave hero went on an adventure with friends';

      // Act
      final sanitized = AgeContentFilter.sanitizeContent(safeText, ageGroup);

      // Assert
      expect(sanitized, equals(safeText), reason: 'Safe content should not be modified');
    });
  });

  group('AgeContentFilter - Event Choices', () {
    test('young age group has very simple choices', () {
      // Arrange
      const ageGroup = AgeGroup.young;
      const context = StoryContext(
        characterName: 'Leo',
        characterType: CharacterType.animal,
        environment: StoryEnvironment.park,
        theme: StoryTheme.friendship,
        currentPage: 2,
      );

      // Act
      final choices = AgeContentFilter.getEventChoices(ageGroup, context);

      // Assert
      expect(choices.length, 2);
      expect(choices[0], 'Go left');
      expect(choices[1], 'Go right');
    });

    test('middle age group has action-oriented choices', () {
      // Arrange
      const ageGroup = AgeGroup.middle;
      const context = StoryContext(
        characterName: 'Luna',
        characterType: CharacterType.mythical,
        environment: StoryEnvironment.forest,
        theme: StoryTheme.adventure,
        currentPage: 3,
      );

      // Act
      final choices = AgeContentFilter.getEventChoices(ageGroup, context);

      // Assert
      expect(choices.length, 2);
      expect(choices[0], 'Help the character');
      expect(choices[1], 'Explore alone');
    });

    test('older age group has moral/strategic choices', () {
      // Arrange
      const ageGroup = AgeGroup.older;
      const context = StoryContext(
        characterName: 'Zara',
        characterType: CharacterType.medieval,
        environment: StoryEnvironment.futuristicCity,
        theme: StoryTheme.mystery,
        currentPage: 6,
      );

      // Act
      final choices = AgeContentFilter.getEventChoices(ageGroup, context);

      // Assert
      expect(choices.length, 2);
      expect(choices[0].toLowerCase().contains('wisdom'), true);
      expect(choices[1].toLowerCase().contains('courage'), true);
    });
  });

  group('AgeContentFilter - Integration Tests', () {
    test('complete content filtering pipeline for young age', () {
      // Arrange
      const ageGroup = AgeGroup.young;

      // Act - Get all configurations
      final config = AgeContentFilter.getStoryConfig(ageGroup);
      final themes = AgeContentFilter.getAllowedThemes(ageGroup);
      final charTypes = AgeContentFilter.getAllowedCharacterTypes(ageGroup);
      final environments = AgeContentFilter.getAllowedEnvironments(ageGroup);
      final prohibited = AgeContentFilter.getProhibitedKeywords(ageGroup);
      final encouraging = AgeContentFilter.getEncouragingKeywords(ageGroup);

      // Assert - all configurations are age-appropriate
      expect(config.textComplexity, TextComplexity.verySimple);
      expect(themes.contains(StoryTheme.friendship), true);
      expect(charTypes.length, 2);
      expect(environments.contains(StoryEnvironment.playground), true);
      expect(prohibited.contains('monster'), true);
      expect(encouraging.contains('happy'), true);

      // Verify content safety
      final testContent = 'A happy ${charTypes[0].label} plays in the ${environments[0].name}';
      expect(AgeContentFilter.isContentAppropriate(testContent, ageGroup), true);
    });

    test('complete content filtering pipeline for older age', () {
      // Arrange
      const ageGroup = AgeGroup.older;

      // Act - Get all configurations
      final config = AgeContentFilter.getStoryConfig(ageGroup);
      final themes = AgeContentFilter.getAllowedThemes(ageGroup);
      final charTypes = AgeContentFilter.getAllowedCharacterTypes(ageGroup);
      final environments = AgeContentFilter.getAllowedEnvironments(ageGroup);
      final prohibited = AgeContentFilter.getProhibitedKeywords(ageGroup);
      final encouraging = AgeContentFilter.getEncouragingKeywords(ageGroup);

      // Assert - all configurations are sophisticated
      expect(config.textComplexity, TextComplexity.moderate);
      expect(themes.contains(StoryTheme.mystery), true);
      expect(charTypes.length, 4);
      expect(environments.contains(StoryEnvironment.spaceStation), true);
      expect(prohibited.contains('monster'), false, reason: 'Older age allows monsters');
      expect(encouraging.contains('wisdom'), true);
    });

    test('configurations remain consistent across multiple calls', () {
      // Arrange
      const ageGroup = AgeGroup.middle;

      // Act - Call multiple times
      final config1 = AgeContentFilter.getStoryConfig(ageGroup);
      final config2 = AgeContentFilter.getStoryConfig(ageGroup);
      final themes1 = AgeContentFilter.getAllowedThemes(ageGroup);
      final themes2 = AgeContentFilter.getAllowedThemes(ageGroup);

      // Assert - results are consistent
      expect(config1.maxPages, config2.maxPages);
      expect(config1.textComplexity, config2.textComplexity);
      expect(themes1.length, themes2.length);
      expect(themes1, themes2);
    });
  });
}
