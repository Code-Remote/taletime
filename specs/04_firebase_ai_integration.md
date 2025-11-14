# Firebase AI Integration Specification

## Overview

TaleTime leverages Firebase AI (Vertex AI) for two critical functions:
1. **Text Generation**: Story content, character names, and narrative elements
2. **Image Generation**: Character images and story scene illustrations using the NanoBanana model

## Critical Requirements

### Character Consistency
**CRITICAL**: The NanoBanana model MUST be used for ALL image generation to ensure character consistency across story pages. This is a non-negotiable requirement for the MVP.

## Firebase Setup

### Prerequisites
```yaml
dependencies:
  firebase_core: ^latest
  firebase_vertexai: ^latest
  firebase_auth: ^latest  # For API authentication
```

### Configuration
```dart
// lib/core/config/firebase_config.dart
class FirebaseConfig {
  static const String projectId = 'taletime-project';
  static const String apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const String appId = String.fromEnvironment('FIREBASE_APP_ID');

  // Vertex AI specific
  static const String location = 'us-central1';
  static const String imageModel = 'imagen-3.0-generate-001'; // NanoBanana
  static const String textModel = 'gemini-1.5-flash';
}
```

## Service Architecture

### Firebase AI Service
```dart
// lib/core/services/firebase_ai_service.dart
class FirebaseAIService {
  late final VertexAI _vertexAI;
  late final GenerativeModel _textModel;
  late final ImageGenerationModel _imageModel;

  Future<void> initialize() async {
    await Firebase.initializeApp();

    _vertexAI = VertexAI.instance;

    _textModel = _vertexAI.generativeModel(
      model: FirebaseConfig.textModel,
      generationConfig: GenerationConfig(
        temperature: 0.8,
        maxOutputTokens: 500,
      ),
    );

    _imageModel = _vertexAI.imageGenerationModel(
      model: FirebaseConfig.imageModel,
    );
  }
}
```

## Text Generation API

### Story Content Generation
```dart
class StoryContentGenerator {
  final FirebaseAIService _aiService;

  Future<String> generateStoryPage({
    required StoryContext context,
    required int pageNumber,
    required AgeGroup ageGroup,
    String? previousChoice,
  }) async {
    final prompt = _buildStoryPrompt(
      context: context,
      pageNumber: pageNumber,
      ageGroup: ageGroup,
      previousChoice: previousChoice,
    );

    final response = await _aiService.generateText(prompt);
    return _filterContent(response, ageGroup);
  }

  String _buildStoryPrompt({
    required StoryContext context,
    required int pageNumber,
    required AgeGroup ageGroup,
    String? previousChoice,
  }) {
    return '''
    Generate page $pageNumber of a children's story with these parameters:

    Character: ${context.character.name}, a ${context.character.type}
    Character Traits: ${context.character.traits.join(', ')}
    Setting: ${context.setting.name}
    Story Theme: ${context.storyTemplate}
    Age Group: ${ageGroup.label} (${ageGroup.minAge}-${ageGroup.maxAge} years)

    ${previousChoice != null ? 'Previous choice: $previousChoice' : ''}

    Requirements:
    - Use age-appropriate vocabulary for ${ageGroup.label}
    - Keep content between 3-5 sentences
    - Include the character's name naturally
    - Maintain story continuity
    - End with a hook for the next page
    - Avoid scary or inappropriate content

    Output only the story text, no formatting or metadata.
    ''';
  }
}
```

### Character Name Generation
```dart
Future<List<String>> generateCharacterNames({
  required CharacterType type,
  required List<String> traits,
  required AgeGroup ageGroup,
}) async {
  final prompt = '''
  Generate 5 creative names for a ${type.name} character with these traits:
  ${traits.join(', ')}

  Requirements:
  - Age-appropriate for ${ageGroup.label}
  - Easy to pronounce
  - Fun and memorable
  - Match the character type

  Output as a comma-separated list.
  ''';

  final response = await _aiService.generateText(prompt);
  return response.split(',').map((e) => e.trim()).toList();
}
```

### Story Event Generation
```dart
Future<StoryEvent> generateStoryEvent({
  required StoryContext context,
  required int currentPage,
  required AgeGroup ageGroup,
}) async {
  final prompt = '''
  Create a decision point for a children's story:

  Current situation: [Previous page content]
  Character: ${context.character.name}
  Age group: ${ageGroup.label}

  Generate two choices that are:
  - Age-appropriate
  - Clearly different outcomes
  - Safe and positive
  - Engaging for children

  Format:
  Description: [Brief situation description]
  Choice 1: [First option]
  Choice 2: [Second option]
  ''';

  final response = await _aiService.generateText(prompt);
  return _parseEventResponse(response);
}
```

## Image Generation API

### Character Image Generation
```dart
class CharacterImageGenerator {
  final FirebaseAIService _aiService;

  Future<String> generateCharacterImage({
    required Character character,
    required AgeGroup ageGroup,
    bool isReference = false,
  }) async {
    final styleGuide = _getAgeAppropriateStyle(ageGroup);

    final prompt = '''
    Create a friendly ${character.type} character for children:

    Character Details:
    - Type: ${character.type}
    - Traits: ${character.traits.join(', ')}
    - Colors: ${character.colorPreferences.join(', ')}

    Style Requirements:
    ${styleGuide}
    - Cartoon/illustration style
    - Friendly and approachable
    - Clear, simple design
    - Bright, cheerful colors
    - No scary or dark elements

    ${isReference ? 'REFERENCE IMAGE - This character design must be consistent in all future images' : ''}
    ''';

    final imageUrl = await _aiService.generateImage(
      prompt: prompt,
      model: 'nanobana', // CRITICAL: Always use NanoBanana
      aspectRatio: '1:1',
      numberOfImages: isReference ? 4 : 1,
    );

    if (isReference) {
      await _saveCharacterReference(character.id, imageUrl);
    }

    return imageUrl;
  }
}
```

### Story Scene Generation
```dart
class StorySceneGenerator {
  final FirebaseAIService _aiService;

  Future<String> generateStoryScene({
    required Character character,
    required String characterReferenceUrl,
    required StorySetting setting,
    required String sceneDescription,
    required AgeGroup ageGroup,
  }) async {
    final styleGuide = _getAgeAppropriateStyle(ageGroup);

    final prompt = '''
    Create a story scene illustration:

    CRITICAL: Include this exact character from reference: $characterReferenceUrl
    Character: ${character.name}, a ${character.type} with traits: ${character.traits.join(', ')}

    Scene Details:
    - Setting: ${setting.name}
    - Action: $sceneDescription
    - Mood: Cheerful and adventurous

    Style Requirements:
    ${styleGuide}
    - Match the style of the reference character EXACTLY
    - Character must be recognizable as the same from reference
    - ${setting.visualElements.join(', ')}
    - Age-appropriate for ${ageGroup.label}

    Technical:
    - Use NanoBanana model for consistency
    - Maintain character proportions and colors from reference
    ''';

    return await _aiService.generateImage(
      prompt: prompt,
      model: 'nanobana',
      referenceImage: characterReferenceUrl,
      aspectRatio: '4:3',
    );
  }
}
```

## Age-Appropriate Content Filters

### Content Style Guides
```dart
class AgeStyleGuide {
  static Map<AgeGroup, String> visualStyles = {
    AgeGroup.ages3to5: '''
      - Very simple, rounded shapes
      - Bright primary colors
      - Large, clear features
      - Minimal background details
      - Happy, smiling expressions
      - Similar to picture book illustrations
    ''',

    AgeGroup.ages6to8: '''
      - More detailed but still cartoon-like
      - Vibrant, varied color palette
      - Expressive characters
      - Interesting but not cluttered backgrounds
      - Adventure-themed elements
      - Similar to animated movie style
    ''',

    AgeGroup.ages9to12: '''
      - Detailed illustration style
      - Sophisticated color schemes
      - Dynamic poses and expressions
      - Rich, detailed environments
      - Fantasy/adventure elements
      - Similar to graphic novel style
    ''',
  };

  static Map<AgeGroup, String> contentFilters = {
    AgeGroup.ages3to5: '''
      - No scary elements
      - No violence or conflict
      - No complex emotions
      - Focus on friendship and kindness
      - Simple cause and effect
    ''',

    AgeGroup.ages6to8: '''
      - Mild challenges allowed
      - No real danger
      - Light conflict resolution
      - Themes of bravery and friendship
      - Simple moral lessons
    ''',

    AgeGroup.ages9to12: '''
      - Adventure and mystery allowed
      - Manageable challenges
      - No graphic content
      - Themes of growth and responsibility
      - Complex problem-solving
    ''',
  };
}
```

## Prompt Engineering Best Practices

### Character Consistency Checklist
1. Always save character reference image URL
2. Include reference URL in EVERY scene generation
3. Explicitly mention "same character as reference"
4. Include character details in every prompt
5. Use NanoBanana model exclusively

### Safety Constraints
```dart
class SafetyConstraints {
  static const List<String> prohibitedContent = [
    'violence',
    'scary',
    'death',
    'weapons',
    'blood',
    'monsters' // except friendly ones
    'darkness',
    'separation from parents',
  ];

  static const List<String> requiredElements = [
    'child-friendly',
    'positive',
    'educational',
    'safe',
    'appropriate',
  ];
}
```

## Error Handling

### Retry Strategy
```dart
class AIRetryStrategy {
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  Future<T> executeWithRetry<T>(
    Future<T> Function() operation,
  ) async {
    int attempts = 0;

    while (attempts < maxRetries) {
      try {
        return await operation();
      } catch (e) {
        attempts++;
        if (attempts >= maxRetries) {
          throw AIGenerationException(
            'Failed after $maxRetries attempts',
            originalError: e,
          );
        }
        await Future.delayed(retryDelay * attempts);
      }
    }

    throw AIGenerationException('Unexpected error in retry logic');
  }
}
```

### Fallback Content
```dart
class FallbackContent {
  static const Map<String, String> fallbackImages = {
    'character_animal': 'assets/fallback/animal_character.png',
    'character_person': 'assets/fallback/person_character.png',
    'character_mythical': 'assets/fallback/mythical_character.png',
    'character_robot': 'assets/fallback/robot_character.png',
  };

  static const List<String> fallbackNames = [
    'Brave Hero',
    'Happy Friend',
    'Smart Explorer',
    'Kind Helper',
  ];

  static const String fallbackStoryText =
    'The adventure continues with new discoveries ahead...';
}
```

## Performance Optimization

### Caching Strategy
```dart
class AIContentCache {
  final Map<String, CachedContent> _cache = {};

  Future<String> getCachedOrGenerate({
    required String cacheKey,
    required Future<String> Function() generator,
    Duration cacheDuration = const Duration(hours: 1),
  }) async {
    if (_cache.containsKey(cacheKey)) {
      final cached = _cache[cacheKey]!;
      if (cached.isValid) {
        return cached.content;
      }
    }

    final content = await generator();
    _cache[cacheKey] = CachedContent(
      content: content,
      timestamp: DateTime.now(),
      duration: cacheDuration,
    );

    return content;
  }
}
```

### Batch Processing
```dart
class BatchImageGenerator {
  Future<List<String>> generateCharacterVariations({
    required Character character,
    required AgeGroup ageGroup,
    int count = 4,
  }) async {
    // Generate multiple variations in one API call
    final images = await _aiService.generateImages(
      prompt: _buildCharacterPrompt(character, ageGroup),
      model: 'nanobana',
      count: count,
      aspectRatio: '1:1',
    );

    return images;
  }
}
```

## Cost Management

### API Call Optimization
- Cache frequently used content (templates, common phrases)
- Batch similar requests when possible
- Use shorter prompts for simple generations
- Implement client-side content variations

### Rate Limiting
```dart
class RateLimiter {
  static const int maxCallsPerMinute = 10;
  static const int maxCallsPerHour = 100;

  final Queue<DateTime> _callTimestamps = Queue();

  Future<bool> canMakeCall() async {
    _cleanOldTimestamps();

    final now = DateTime.now();
    final minuteCount = _callTimestamps.where(
      (t) => now.difference(t).inMinutes < 1
    ).length;

    final hourCount = _callTimestamps.where(
      (t) => now.difference(t).inHours < 1
    ).length;

    return minuteCount < maxCallsPerMinute &&
           hourCount < maxCallsPerHour;
  }

  void recordCall() {
    _callTimestamps.add(DateTime.now());
  }
}
```

## Testing Strategy

### Mock AI Service
```dart
class MockFirebaseAIService implements FirebaseAIService {
  @override
  Future<String> generateText(String prompt) async {
    await Future.delayed(Duration(seconds: 1));
    return 'Mock story content for testing...';
  }

  @override
  Future<String> generateImage(ImageGenerationRequest request) async {
    await Future.delayed(Duration(seconds: 2));
    return 'https://placeholder.com/image.jpg';
  }
}
```

### Integration Testing
- Test character consistency across multiple generations
- Verify age-appropriate content filtering
- Test error handling and retries
- Validate caching behavior
- Check rate limiting functionality

## Monitoring and Analytics

### Metrics to Track
- Average generation time per content type
- Success/failure rates
- Retry counts
- Cache hit rates
- API costs per user session

### Logging
```dart
class AIServiceLogger {
  void logGeneration({
    required String type,
    required Duration duration,
    required bool success,
    String? error,
  }) {
    final log = {
      'type': type,
      'duration_ms': duration.inMilliseconds,
      'success': success,
      'error': error,
      'timestamp': DateTime.now().toIso8601String(),
    };

    // Send to analytics service
    Analytics.track('ai_generation', log);
  }
}
```