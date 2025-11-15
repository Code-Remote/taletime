import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/utils/age_content_filter.dart';
import 'package:taletime/core/utils/text_validator.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/user/domain/entities/user_entity.dart';

/// Service for Firebase AI integration
/// Handles AI-powered content generation including:
/// - Character name generation
/// - Story content generation
/// - Image generation with NanoBanana model for consistency
class FirebaseAIService {
  FirebaseAIService();

  late final FirebaseVertexAI _vertexAI;
  late final GenerativeModel _textModel;
  static const String _nanoBananaModel = 'nanobana'; // Model for character consistency

  // Initialize the service and models
  Future<void> initialize() async {
    // Get FirebaseVertexAI instance
    _vertexAI = FirebaseVertexAI.instance;

    // Initialize text generation model
    _textModel = _vertexAI.generativeModel(
      model: 'gemini-1.5-flash',
      generationConfig: GenerationConfig(
        temperature: 0.8,
        maxOutputTokens: 500,
        topP: 0.95,
        topK: 40,
      ),
      safetySettings: [
        SafetySetting(
          HarmCategory.harassment,
          HarmBlockThreshold.medium,
        ),
        SafetySetting(
          HarmCategory.hateSpeech,
          HarmBlockThreshold.medium,
        ),
        SafetySetting(
          HarmCategory.dangerousContent,
          HarmBlockThreshold.medium,
        ),
        SafetySetting(
          HarmCategory.sexuallyExplicit,
          HarmBlockThreshold.medium,
        ),
      ],
    );
  }

  /// Generate character names based on type and traits
  Future<Result<List<String>, AppException>> generateCharacterNames({
    required CharacterType type,
    required List<String> traits,
    required AgeGroup ageGroup,
  }) async {
    try {
      final prompt = _buildCharacterNamePrompt(
        type: type,
        traits: traits,
        ageGroup: ageGroup,
      );

      final content = [Content.text(prompt)];
      final response = await _textModel.generateContent(content);

      if (response.text == null) {
        return Result.failure(
          AppException(message: 'Failed to generate character names'),
        );
      }

      // Parse the response to extract names
      final names = _parseCharacterNames(response.text!);

      if (names.isEmpty) {
        return Result.failure(
          AppException(message: 'No valid names generated'),
        );
      }

      return Result.success(names);
    } catch (e) {
      return Result.failure(
        AppException(
          message: 'Character name generation failed: ${e.toString()}',
        ),
      );
    }
  }

  /// Generate story content for a page
  Future<Result<String, AppException>> generateStoryContent({
    required String characterName,
    required CharacterType characterType,
    required List<String> traits,
    required String setting,
    required String storyTemplate,
    required int pageNumber,
    required AgeGroup ageGroup,
    String? previousChoice,
  }) async {
    try {
      final prompt = _buildStoryContentPrompt(
        characterName: characterName,
        characterType: characterType,
        traits: traits,
        setting: setting,
        storyTemplate: storyTemplate,
        pageNumber: pageNumber,
        ageGroup: ageGroup,
        previousChoice: previousChoice,
      );

      final content = [Content.text(prompt)];
      final response = await _textModel.generateContent(content);

      if (response.text == null) {
        return Result.failure(
          AppException(message: 'Failed to generate story content'),
        );
      }

      // Filter content for age appropriateness
      var filteredContent = _filterContentForAge(response.text!, ageGroup);

      // Validate text meets length and complexity requirements
      final validationResult = TextValidator.validate(filteredContent, ageGroup);

      // If text is too long, truncate it intelligently
      if (!validationResult.lengthValid && validationResult.wordCount > AgeContentFilter.getStoryConfig(ageGroup).maxTextLength) {
        filteredContent = TextValidator.truncateToLength(filteredContent, ageGroup);
      }

      // If text is too short or has other issues, log warning but still return
      // (In production, you might want to retry generation)
      if (!validationResult.isValid) {
        print('Warning: Generated content validation issues: ${validationResult.getIssuesDescription()}');
      }

      return Result.success(filteredContent);
    } catch (e) {
      return Result.failure(
        AppException(
          message: 'Story generation failed: ${e.toString()}',
        ),
      );
    }
  }

  // Private helper methods

  String _buildCharacterNamePrompt({
    required CharacterType type,
    required List<String> traits,
    required AgeGroup ageGroup,
  }) {
    final ageRange = _getAgeRangeDescription(ageGroup);
    final traitList = traits.join(', ');

    return '''
Generate 5 creative and fun character names for a ${type.label} character with these traits: $traitList.

Requirements:
- Names should be appropriate for children aged $ageRange
- Names should be easy to pronounce and remember
- Names should reflect the character traits when possible
- Each name should be unique and imaginative
- Names can include a descriptive title (e.g., "Leo the Brave")
- Keep names positive and friendly

Output format: Return exactly 5 names, one per line, with no numbering or bullet points.
''';
  }

  String _buildStoryContentPrompt({
    required String characterName,
    required CharacterType characterType,
    required List<String> traits,
    required String setting,
    required String storyTemplate,
    required int pageNumber,
    required AgeGroup ageGroup,
    String? previousChoice,
  }) {
    final ageRange = _getAgeRangeDescription(ageGroup);
    final storyConfig = AgeContentFilter.getStoryConfig(ageGroup);
    final vocabularyGuidelines = AgeContentFilter.getVocabularyPrompt(ageGroup);
    final encouragingKeywords = AgeContentFilter.getEncouragingKeywords(ageGroup);
    final prohibitedKeywords = AgeContentFilter.getProhibitedKeywords(ageGroup);

    return '''
Generate page $pageNumber of a children's story with these parameters:

Character: $characterName, a ${characterType.label}
Character Traits: ${traits.join(', ')}
Setting: $setting
Story Premise: $storyTemplate
Age Group: $ageRange (${storyConfig.textComplexity.name} complexity)
${previousChoice != null ? 'Previous choice made: $previousChoice' : ''}

Text Length Requirements:
- Write text that is approximately ${storyConfig.maxTextLength} words in length
- Keep paragraphs short and easy to read
- Each sentence should be age-appropriate in length

Vocabulary and Complexity:
$vocabularyGuidelines

Content Guidelines:
- Include positive themes and words: ${encouragingKeywords.take(5).join(', ')}
- Absolutely avoid these words: ${prohibitedKeywords.take(8).join(', ')}
- Include the character's name naturally in the text
- Maintain story continuity from previous pages
- Keep the tone cheerful, positive, and age-appropriate
- No scary, violent, or inappropriate content
- If this is page ${storyConfig.maxPages} (final page), ensure a happy ending that resolves the story positively
${(storyConfig.eventPages.contains(pageNumber)) ? '- End with a situation that requires the character to make a choice' : '- End with anticipation for the next page'}

Output only the story text for this page, with no formatting, numbering, or metadata.
''';
  }

  List<String> _parseCharacterNames(String response) {
    // Split by newlines and filter out empty lines
    final lines = response.split('\n')
        .where((line) => line.trim().isNotEmpty)
        .map((line) => line.trim())
        .toList();

    // Take maximum 5 names
    return lines.take(5).toList();
  }

  String _filterContentForAge(String content, AgeGroup ageGroup) {
    // Use comprehensive age-appropriate filtering from AgeContentFilter
    final sanitized = AgeContentFilter.sanitizeContent(content, ageGroup);

    // Validate that content is appropriate
    if (!AgeContentFilter.isContentAppropriate(sanitized, ageGroup)) {
      // If content still contains prohibited words after sanitization,
      // we should regenerate or use a fallback
      return _getFallbackContent(ageGroup);
    }

    return sanitized;
  }

  String _getFallbackContent(AgeGroup ageGroup) {
    // Provide safe fallback content based on age group
    return switch (ageGroup) {
      AgeGroup.young => 'The adventure continues with new friends and fun discoveries.',
      AgeGroup.middle => 'An exciting new chapter begins with amazing possibilities ahead.',
      AgeGroup.older => 'The journey takes an unexpected turn, leading to fascinating revelations.',
    };
  }

  String _getAgeRangeDescription(AgeGroup ageGroup) {
    return switch (ageGroup) {
      AgeGroup.young => '3-5 years',
      AgeGroup.middle => '6-8 years',
      AgeGroup.older => '9-12 years',
    };
  }

  // Future methods for image generation (to be implemented later)

  /// Generate character images using NanoBanana model for consistency
  Future<Result<String, AppException>> generateCharacterImage({
    required String characterName,
    required CharacterType characterType,
    required List<String> traits,
    required List<String> colors,
    required AgeGroup ageGroup,
    required bool isReference,
  }) async {
    // TODO: Implement with NanoBanana model when image generation is set up
    return Result.failure(
      AppException(message: 'Image generation not yet implemented'),
    );
  }

  /// Generate story scene images maintaining character consistency
  Future<Result<String, AppException>> generateStorySceneImage({
    required String characterReferenceUrl,
    required String characterDescription,
    required String sceneDescription,
    required String setting,
    required AgeGroup ageGroup,
  }) async {
    // TODO: Implement with NanoBanana model for character consistency
    return Result.failure(
      AppException(message: 'Scene image generation not yet implemented'),
    );
  }

  /// Generate a story event with choices for decision points
  Future<Result<StoryEventData, AppException>> generateStoryEvent({
    required String characterName,
    required CharacterType characterType,
    required List<String> traits,
    required String setting,
    required String currentSituation,
    required int eventNumber,
    required AgeGroup ageGroup,
  }) async {
    try {
      final prompt = _buildEventPrompt(
        characterName: characterName,
        characterType: characterType,
        traits: traits,
        setting: setting,
        currentSituation: currentSituation,
        eventNumber: eventNumber,
        ageGroup: ageGroup,
      );

      final content = [Content.text(prompt)];
      final response = await _textModel.generateContent(content);

      if (response.text == null) {
        return Result.failure(
          AppException(message: 'Failed to generate story event'),
        );
      }

      // Parse the event from response
      final eventData = _parseEventResponse(response.text!, ageGroup);

      return Result.success(eventData);
    } catch (e) {
      return Result.failure(
        AppException(
          message: 'Event generation failed: ${e.toString()}',
        ),
      );
    }
  }

  String _buildEventPrompt({
    required String characterName,
    required CharacterType characterType,
    required List<String> traits,
    required String setting,
    required String currentSituation,
    required int eventNumber,
    required AgeGroup ageGroup,
  }) {
    final ageRange = _getAgeRangeDescription(ageGroup);
    final storyConfig = AgeContentFilter.getStoryConfig(ageGroup);

    return '''
Generate a decision point (Event $eventNumber) for a children's story:

Character: $characterName, a ${characterType.label} with traits: ${traits.join(', ')}
Setting: $setting
Current Situation: $currentSituation
Age Group: $ageRange

Requirements:
- Create a situation where $characterName must make a choice
- Generate exactly 2 distinct choices that are age-appropriate
- Choices should have clearly different outcomes
- Keep choices positive and safe (no danger or scary options)
- Each choice should be 3-8 words long
- Choices should match the character's personality traits

Output format (use exactly this structure):
DESCRIPTION: [1-2 sentences describing the situation requiring a choice]
CHOICE1: [First choice text]
ICON1: [Single emoji that represents this choice]
CHOICE2: [Second choice text]
ICON2: [Single emoji that represents this choice]

Example:
DESCRIPTION: $characterName finds two paths in the forest. One glows softly, the other has colorful flowers.
CHOICE1: Follow the glowing path
ICON1: ✨
CHOICE2: Explore the flower path
ICON2: 🌸
''';
  }

  StoryEventData _parseEventResponse(String response, AgeGroup ageGroup) {
    // Parse the structured response
    final lines = response.split('\n').where((line) => line.trim().isNotEmpty).toList();

    String description = '';
    String choice1Text = '';
    String choice1Icon = '✨';
    String choice2Text = '';
    String choice2Icon = '🌸';

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.startsWith('DESCRIPTION:')) {
        description = trimmed.substring('DESCRIPTION:'.length).trim();
      } else if (trimmed.startsWith('CHOICE1:')) {
        choice1Text = trimmed.substring('CHOICE1:'.length).trim();
      } else if (trimmed.startsWith('ICON1:')) {
        choice1Icon = trimmed.substring('ICON1:'.length).trim();
      } else if (trimmed.startsWith('CHOICE2:')) {
        choice2Text = trimmed.substring('CHOICE2:'.length).trim();
      } else if (trimmed.startsWith('ICON2:')) {
        choice2Icon = trimmed.substring('ICON2:'.length).trim();
      }
    }

    // Validate we got all required parts
    if (description.isEmpty || choice1Text.isEmpty || choice2Text.isEmpty) {
      // Return fallback event
      return StoryEventData(
        description: 'A choice appears on the path ahead.',
        choice1Text: 'Go left',
        choice1Icon: '⬅️',
        choice2Text: 'Go right',
        choice2Icon: '➡️',
      );
    }

    return StoryEventData(
      description: description,
      choice1Text: choice1Text,
      choice1Icon: choice1Icon,
      choice2Text: choice2Text,
      choice2Icon: choice2Icon,
    );
  }
}

/// Data class for story event generation results
class StoryEventData {
  final String description;
  final String choice1Text;
  final String choice1Icon;
  final String choice2Text;
  final String choice2Icon;

  StoryEventData({
    required this.description,
    required this.choice1Text,
    required this.choice1Icon,
    required this.choice2Text,
    required this.choice2Icon,
  });
}