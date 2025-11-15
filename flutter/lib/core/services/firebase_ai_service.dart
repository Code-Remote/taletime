import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/theme/app_colors.dart';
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

      // Filter and validate content for age appropriateness
      final filteredContent = _filterContentForAge(response.text!, ageGroup);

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
    final textLength = _getTextLengthForAge(ageGroup);
    final complexityLevel = _getComplexityForAge(ageGroup);

    return '''
Generate page $pageNumber of a children's story with these parameters:

Character: $characterName, a ${characterType.label}
Character Traits: ${traits.join(', ')}
Setting: $setting
Story Premise: $storyTemplate
Age Group: $ageRange
${previousChoice != null ? 'Previous choice made: $previousChoice' : ''}

Requirements:
- Write exactly $textLength sentences
- Use $complexityLevel vocabulary and sentence structure
- Include the character's name naturally in the text
- Maintain story continuity from previous pages
- Keep the tone cheerful and age-appropriate
- No scary, violent, or inappropriate content
- If this is page 9 (final page), ensure a happy ending
${pageNumber == 3 || pageNumber == 6 ? '- End with a situation that requires a choice' : '- End with anticipation for the next page'}

Output only the story text for this page, with no formatting or metadata.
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
    // Apply age-appropriate filtering
    // This is a simplified version - in production, you might want more sophisticated filtering

    // Remove any potentially inappropriate words (example list)
    final inappropriateWords = ['scary', 'death', 'kill', 'blood', 'weapon'];
    String filtered = content;

    for (final word in inappropriateWords) {
      filtered = filtered.replaceAll(RegExp(word, caseSensitive: false), '***');
    }

    return filtered;
  }

  String _getAgeRangeDescription(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return '3-5 years';
      case AgeGroup.middle:
        return '6-8 years';
      case AgeGroup.older:
        return '9-12 years';
    }
  }

  String _getTextLengthForAge(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return '2-3 short';
      case AgeGroup.middle:
        return '3-4';
      case AgeGroup.older:
        return '4-5';
    }
  }

  String _getComplexityForAge(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return 'very simple';
      case AgeGroup.middle:
        return 'simple to moderate';
      case AgeGroup.older:
        return 'moderate to complex';
    }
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
}