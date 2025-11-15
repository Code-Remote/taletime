import 'package:taletime/core/theme/app_colors.dart';

/// Provides age-based content filtering and configuration for TaleTime
///
/// This utility class centralizes all age-related content decisions,
/// ensuring consistent age-appropriate experiences throughout the app.
class AgeContentFilter {
  /// Private constructor to prevent instantiation
  AgeContentFilter._();

  /// Story configuration based on age group
  static StoryConfig getStoryConfig(AgeGroup ageGroup) {
    return switch (ageGroup) {
      AgeGroup.young => const StoryConfig(
          maxPages: 5,
          maxTextLength: 50,
          eventPages: [2],
          choiceComplexity: ChoiceComplexity.simple,
          allowComplexNarratives: false,
          characterGridSize: 4,
          textComplexity: TextComplexity.verySimple,
        ),
      AgeGroup.middle => const StoryConfig(
          maxPages: 9,
          maxTextLength: 100,
          eventPages: [3, 6],
          choiceComplexity: ChoiceComplexity.moderate,
          allowComplexNarratives: false,
          characterGridSize: 6,
          textComplexity: TextComplexity.simple,
        ),
      AgeGroup.older => const StoryConfig(
          maxPages: 9,
          maxTextLength: 150,
          eventPages: [3, 6],
          choiceComplexity: ChoiceComplexity.complex,
          allowComplexNarratives: true,
          characterGridSize: 8,
          textComplexity: TextComplexity.moderate,
        ),
    };
  }

  /// Content themes appropriate for each age group
  static List<StoryTheme> getAllowedThemes(AgeGroup ageGroup) {
    return switch (ageGroup) {
      AgeGroup.young => [
          StoryTheme.friendship,
          StoryTheme.animals,
          StoryTheme.family,
          StoryTheme.colors,
          StoryTheme.shapes,
          StoryTheme.nature,
        ],
      AgeGroup.middle => [
          StoryTheme.friendship,
          StoryTheme.animals,
          StoryTheme.adventure,
          StoryTheme.magic,
          StoryTheme.school,
          StoryTheme.sports,
          StoryTheme.nature,
          StoryTheme.fantasy,
        ],
      AgeGroup.older => [
          StoryTheme.adventure,
          StoryTheme.mystery,
          StoryTheme.friendship,
          StoryTheme.fantasy,
          StoryTheme.science,
          StoryTheme.history,
          StoryTheme.sports,
          StoryTheme.technology,
          StoryTheme.space,
        ],
    };
  }

  /// Character types available for each age group
  static List<CharacterType> getAllowedCharacterTypes(AgeGroup ageGroup) {
    return switch (ageGroup) {
      AgeGroup.young => [
          CharacterType.friendlyAnimal,
          CharacterType.familyMember,
          CharacterType.toyCharacter,
        ],
      AgeGroup.middle => [
          CharacterType.friendlyAnimal,
          CharacterType.magicalCreature,
          CharacterType.superhero,
          CharacterType.explorer,
          CharacterType.student,
        ],
      AgeGroup.older => [
          CharacterType.magicalCreature,
          CharacterType.superhero,
          CharacterType.explorer,
          CharacterType.scientist,
          CharacterType.detective,
          CharacterType.athlete,
          CharacterType.inventor,
        ],
    };
  }

  /// Settings/environments available for each age group
  static List<StoryEnvironment> getAllowedEnvironments(AgeGroup ageGroup) {
    return switch (ageGroup) {
      AgeGroup.young => [
          StoryEnvironment.home,
          StoryEnvironment.playground,
          StoryEnvironment.park,
          StoryEnvironment.farm,
          StoryEnvironment.beach,
        ],
      AgeGroup.middle => [
          StoryEnvironment.forest,
          StoryEnvironment.castle,
          StoryEnvironment.school,
          StoryEnvironment.city,
          StoryEnvironment.mountain,
          StoryEnvironment.ocean,
          StoryEnvironment.magicalKingdom,
        ],
      AgeGroup.older => [
          StoryEnvironment.ancientRuins,
          StoryEnvironment.spaceStation,
          StoryEnvironment.underwaterCity,
          StoryEnvironment.futuristicCity,
          StoryEnvironment.mysteriousIsland,
          StoryEnvironment.hauntedMansion,
          StoryEnvironment.alienPlanet,
        ],
    };
  }

  /// Keywords to avoid in content generation for each age group
  static List<String> getProhibitedKeywords(AgeGroup ageGroup) {
    // Base prohibited words for all ages
    final baseProhibited = [
      'death',
      'kill',
      'murder',
      'blood',
      'violence',
      'war',
      'weapon',
      'gun',
      'knife',
      'hurt',
      'pain',
      'scary',
      'horror',
      'nightmare',
      'demon',
      'devil',
    ];

    return switch (ageGroup) {
      AgeGroup.young => [
          ...baseProhibited,
          'monster',
          'dark',
          'alone',
          'lost',
          'abandoned',
          'separation',
          'danger',
        ],
      AgeGroup.middle => [
          ...baseProhibited,
          'gore',
          'torture',
          'abuse',
        ],
      AgeGroup.older => baseProhibited,
    };
  }

  /// Positive keywords to encourage in content for each age group
  static List<String> getEncouragingKeywords(AgeGroup ageGroup) {
    return switch (ageGroup) {
      AgeGroup.young => [
          'friendly',
          'happy',
          'fun',
          'play',
          'laugh',
          'smile',
          'hug',
          'love',
          'family',
          'safe',
          'bright',
          'colorful',
        ],
      AgeGroup.middle => [
          'brave',
          'adventure',
          'discover',
          'friendship',
          'teamwork',
          'magic',
          'exciting',
          'curious',
          'creative',
          'helpful',
        ],
      AgeGroup.older => [
          'challenge',
          'mystery',
          'solve',
          'explore',
          'achieve',
          'courage',
          'wisdom',
          'strategy',
          'innovation',
          'perseverance',
        ],
    };
  }

  /// Get vocabulary complexity level for text generation
  static String getVocabularyPrompt(AgeGroup ageGroup) {
    return switch (ageGroup) {
      AgeGroup.young => '''
        Use very simple vocabulary suitable for ages 3-5:
        - Short, common words only
        - Present tense primarily
        - Simple sentence structure
        - One idea per sentence
        - Repetition for emphasis
        - Maximum 5-7 words per sentence
      ''',
      AgeGroup.middle => '''
        Use simple vocabulary suitable for ages 6-8:
        - Common words with some variety
        - Mix of tenses (past, present, future)
        - Compound sentences allowed
        - Descriptive adjectives
        - Maximum 10-12 words per sentence
      ''',
      AgeGroup.older => '''
        Use moderate vocabulary suitable for ages 9-12:
        - Varied vocabulary with some advanced words
        - All tenses and complex grammar
        - Complex sentence structures
        - Rich descriptions
        - Metaphors and similes allowed
        - Maximum 15-18 words per sentence
      ''',
    };
  }

  /// Get image style prompt for AI generation
  static String getImageStylePrompt(AgeGroup ageGroup) {
    return switch (ageGroup) {
      AgeGroup.young => '''
        Cartoon style for ages 3-5:
        - Very simple, rounded shapes
        - Bright, primary colors
        - Large, clear features
        - Minimal background details
        - Happy, smiling expressions
        - Similar to picture book illustrations
        - No shadows or complex lighting
      ''',
      AgeGroup.middle => '''
        Animated style for ages 6-8:
        - Colorful cartoon style
        - Vibrant, varied color palette
        - Expressive characters
        - Interesting but not cluttered backgrounds
        - Adventure-themed elements
        - Similar to animated movie style
        - Soft shadows and lighting
      ''',
      AgeGroup.older => '''
        Detailed illustration style for ages 9-12:
        - More realistic proportions
        - Sophisticated color schemes
        - Dynamic poses and expressions
        - Rich, detailed environments
        - Fantasy/adventure elements
        - Similar to graphic novel style
        - Dramatic lighting and shadows
      ''',
    };
  }

  /// Decision/choice complexity for story events
  static List<String> getEventChoices(AgeGroup ageGroup, StoryContext context) {
    return switch (ageGroup) {
      AgeGroup.young => [
          'Go left',
          'Go right',
        ],
      AgeGroup.middle => [
          'Help the character',
          'Explore alone',
        ],
      AgeGroup.older => [
          'Use wisdom to solve the puzzle',
          'Use courage to face the challenge',
        ],
    };
  }

  /// Check if a text contains prohibited content
  static bool isContentAppropriate(String text, AgeGroup ageGroup) {
    final prohibited = getProhibitedKeywords(ageGroup);
    final lowerText = text.toLowerCase();

    for (final word in prohibited) {
      if (lowerText.contains(word.toLowerCase())) {
        return false;
      }
    }

    return true;
  }

  /// Filter and sanitize generated content
  static String sanitizeContent(String text, AgeGroup ageGroup) {
    var sanitized = text;
    final prohibited = getProhibitedKeywords(ageGroup);

    for (final word in prohibited) {
      // Replace prohibited words with safe alternatives
      sanitized = sanitized.replaceAll(
        RegExp(word, caseSensitive: false),
        _getSafeAlternative(word),
      );
    }

    return sanitized;
  }

  /// Get safe alternative words for prohibited content
  static String _getSafeAlternative(String prohibitedWord) {
    final alternatives = {
      'scary': 'surprising',
      'dark': 'mysterious',
      'alone': 'independent',
      'lost': 'exploring',
      'monster': 'creature',
      'danger': 'challenge',
    };

    return alternatives[prohibitedWord.toLowerCase()] ?? 'interesting';
  }
}

/// Configuration for story generation based on age
class StoryConfig {
  final int maxPages;
  final int maxTextLength;
  final List<int> eventPages;
  final ChoiceComplexity choiceComplexity;
  final bool allowComplexNarratives;
  final int characterGridSize;
  final TextComplexity textComplexity;

  const StoryConfig({
    required this.maxPages,
    required this.maxTextLength,
    required this.eventPages,
    required this.choiceComplexity,
    required this.allowComplexNarratives,
    required this.characterGridSize,
    required this.textComplexity,
  });
}

/// Story themes
enum StoryTheme {
  friendship,
  animals,
  family,
  adventure,
  magic,
  school,
  sports,
  nature,
  fantasy,
  mystery,
  science,
  history,
  technology,
  space,
  colors,
  shapes,
}

/// Character types
enum CharacterType {
  friendlyAnimal,
  familyMember,
  toyCharacter,
  magicalCreature,
  superhero,
  explorer,
  student,
  scientist,
  detective,
  athlete,
  inventor,
}

/// Story environments/settings
enum StoryEnvironment {
  home,
  playground,
  park,
  farm,
  beach,
  forest,
  castle,
  school,
  city,
  mountain,
  ocean,
  magicalKingdom,
  ancientRuins,
  spaceStation,
  underwaterCity,
  futuristicCity,
  mysteriousIsland,
  hauntedMansion,
  alienPlanet,
}

/// Choice complexity levels
enum ChoiceComplexity {
  simple,    // Binary, clear choices
  moderate,  // Action-oriented choices
  complex,   // Moral/strategic choices
}

/// Text complexity levels
enum TextComplexity {
  verySimple,  // Ages 3-5
  simple,      // Ages 6-8
  moderate,    // Ages 9-12
}

/// Story context for generating appropriate content
class StoryContext {
  final String characterName;
  final CharacterType characterType;
  final StoryEnvironment environment;
  final StoryTheme theme;
  final int currentPage;

  const StoryContext({
    required this.characterName,
    required this.characterType,
    required this.environment,
    required this.theme,
    required this.currentPage,
  });
}