import 'dart:convert';
import 'dart:typed_data';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/utils/age_content_filter.dart';
import 'package:taletime/core/utils/text_validator.dart';
import 'package:taletime/core/utils/ai_retry_strategy.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';

/// Service for Firebase AI integration
/// Handles AI-powered content generation including:
/// - Character name generation
/// - Story content generation
/// - Image generation with NanoBanana model for consistency
class FirebaseAIService {
  FirebaseAIService();

  late final FirebaseAI _firebaseAI;
  late final FirebaseAI _googleAI;
  late final GenerativeModel _textModel;
  late final GenerativeModel _geminiImageModel;
  late final ImagenModel _imagenModel;
  static const String _imagenModelName = 'imagen-3.0-capability-001'; // Imagen model for consistency
  // Try different model names - gemini-2.0-flash-exp supports image generation
  static const String _geminiImageModelName = 'gemini-2.5-flash-image';
  static const String _vertexLocation = 'us-central1'; // Vertex AI location

  // Initialize the service and models
  Future<void> initialize() async {
    // Get FirebaseAI instance with Vertex AI location
    _firebaseAI = FirebaseAI.vertexAI(location: _vertexLocation);

    // Get FirebaseAI instance with Google AI (Gemini Developer API)
    _googleAI = FirebaseAI.googleAI();

    // Initialize Gemini image generation model (gemini-3-pro-image-preview)
    _geminiImageModel = _googleAI.generativeModel(
      model: _geminiImageModelName,
      generationConfig: GenerationConfig(
        responseModalities: [ResponseModalities.text, ResponseModalities.image],
      ),
    );

    // Initialize text generation model
    _textModel = _firebaseAI.generativeModel(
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
          HarmBlockMethod.probability,
        ),
        SafetySetting(
          HarmCategory.hateSpeech,
          HarmBlockThreshold.medium,
          HarmBlockMethod.probability,
        ),
        SafetySetting(
          HarmCategory.dangerousContent,
          HarmBlockThreshold.medium,
          HarmBlockMethod.probability,
        ),
        SafetySetting(
          HarmCategory.sexuallyExplicit,
          HarmBlockThreshold.medium,
          HarmBlockMethod.probability,
        ),
      ],
    );

    // Initialize Imagen model for image generation with safe settings
    _imagenModel = _firebaseAI.imagenModel(
      model: _imagenModelName,
      generationConfig: ImagenGenerationConfig(
        numberOfImages: 1,
        aspectRatio: ImagenAspectRatio.landscape16x9,
        imageFormat: ImagenFormat.jpeg(compressionQuality: 85),
      ),
      safetySettings: ImagenSafetySettings(
        ImagenSafetyFilterLevel.blockMediumAndAbove,
        ImagenPersonFilterLevel.allowAdult,
      ),
    );
  }

  /// Generate character names based on type and traits
  Future<Result<List<String>, AppException>> generateCharacterNames({
    required CharacterType type,
    required List<String> traits,
    required AgeGroup ageGroup,
  }) async {
    try {
      // Use retry strategy for AI generation
      final names = await AIRetryStrategy.executeWithRetry(() async {
        final prompt = _buildCharacterNamePrompt(
          type: type,
          traits: traits,
          ageGroup: ageGroup,
        );

        final content = [Content.text(prompt)];
        final response = await _textModel.generateContent(content);

        if (response.text == null) {
          throw AppException(message: 'Failed to generate character names');
        }

        // Parse the response to extract names
        final parsedNames = _parseCharacterNames(response.text!);

        if (parsedNames.isEmpty) {
          throw AppException(message: 'No valid names generated');
        }

        return parsedNames;
      });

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
      // Use retry strategy for AI generation
      final content = await AIRetryStrategy.executeWithRetry(() async {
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

        final contentList = [Content.text(prompt)];
        final response = await _textModel.generateContent(contentList);

        if (response.text == null) {
          throw AppException(message: 'Failed to generate story content');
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
        if (!validationResult.isValid) {
          print('Warning: Generated content validation issues: ${validationResult.getIssuesDescription()}');
        }

        return filteredContent;
      });

      return Result.success(content);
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

  /// Generate character images using Imagen model for consistency
  /// Returns base64 encoded image data that can be stored and used as reference
  Future<Result<String, AppException>> generateCharacterImage({
    required String characterName,
    required CharacterType characterType,
    required List<String> traits,
    required List<String> colors,
    required AgeGroup ageGroup,
    required bool isReference,
  }) async {
    try {
      // Use retry strategy for AI generation
      final base64Image = await AIRetryStrategy.executeWithRetry(() async {
        final prompt = _buildCharacterImagePrompt(
          characterName: characterName,
          characterType: characterType,
          traits: traits,
          colors: colors,
          ageGroup: ageGroup,
          isReference: isReference,
        );

        // Generate image using Imagen model
        final response = await _imagenModel.generateImages(prompt);

        if (response.images.isEmpty) {
          throw AppException(
            message: response.filteredReason ?? 'No images were generated',
          );
        }

        // Get the first generated image
        final imageBytes = response.images.first.bytesBase64Encoded;

        // Convert to base64 string for storage
        return _bytesToBase64(imageBytes);
      });

      return Result.success(base64Image);
    } catch (e) {
      return Result.failure(
        AppException(
          message: 'Character image generation failed: ${e.toString()}',
        ),
      );
    }
  }

  /// Generate story scene images maintaining character consistency
  /// Uses the character reference image to maintain visual consistency across scenes
  Future<Result<String, AppException>> generateStorySceneImage({
    required String characterReferenceBase64,
    required String characterName,
    required CharacterType characterType,
    required String sceneDescription,
    required String setting,
    required AgeGroup ageGroup,
  }) async {
    try {
      // Use retry strategy for AI generation
      final base64Image = await AIRetryStrategy.executeWithRetry(() async {
        // Convert base64 reference image back to bytes
        final referenceBytes = _base64ToBytes(characterReferenceBase64);

        // Create ImagenInlineImage for subject reference
        final referenceImage = ImagenInlineImage(
          bytesBase64Encoded: referenceBytes,
          mimeType: 'image/jpeg',
        );

        // Create subject reference for character consistency
        final subjectReference = ImagenSubjectReference(
          image: referenceImage,
          referenceId: 1,
          description: '${characterType.label} character named $characterName',
          subjectType: _getSubjectType(characterType),
        );

        // Build the scene prompt with character reference
        final scenePrompt = _buildSceneImagePrompt(
          characterName: characterName,
          sceneDescription: sceneDescription,
          setting: setting,
          ageGroup: ageGroup,
        );

        // Generate image with subject customization for consistency
        final response = await _imagenModel.editImage(
          [subjectReference],
          scenePrompt,
          config: ImagenEditingConfig(
            editSteps: 50, // Higher quality for story scenes
          ),
        );

        if (response.images.isEmpty) {
          throw AppException(
            message: response.filteredReason ?? 'No scene images were generated',
          );
        }

        // Get the first generated image
        final imageBytes = response.images.first.bytesBase64Encoded;

        // Convert to base64 string for storage
        return _bytesToBase64(imageBytes);
      });

      return Result.success(base64Image);
    } catch (e) {
      return Result.failure(
        AppException(
          message: 'Scene image generation failed: ${e.toString()}',
        ),
      );
    }
  }

  /// Generate an image using Gemini 3 Pro Image Preview model
  /// This model can generate images directly from text prompts
  /// Returns base64 encoded image data
  Future<Result<String, AppException>> generateImageWithGemini({
    required String prompt,
  }) async {
    try {
      final base64Image = await AIRetryStrategy.executeWithRetry(() async {
        final content = [Content.text(prompt)];
        final response = await _geminiImageModel.generateContent(content);

        // Check if the response contains image data
        if (response.inlineDataParts.isNotEmpty) {
          final imageBytes = response.inlineDataParts.first.bytes;
          return _bytesToBase64(imageBytes);
        }

        // If no images were generated, throw an error
        throw AppException(
          message: response.text ?? 'No images were generated',
        );
      });

      return Result.success(base64Image);
    } catch (e) {
      return Result.failure(
        AppException(
          message: 'Gemini image generation failed: ${e.toString()}',
        ),
      );
    }
  }

  /// Generate a character image using Gemini 3 Pro Image Preview model
  /// Returns base64 encoded image data
  Future<Result<String, AppException>> generateCharacterImageWithGemini({
    required String characterName,
    required CharacterType characterType,
    required List<String> traits,
    required List<String> colors,
    required AgeGroup ageGroup,
  }) async {
    try {
      final base64Image = await AIRetryStrategy.executeWithRetry(() async {
        final prompt = _buildCharacterImagePrompt(
          characterName: characterName,
          characterType: characterType,
          traits: traits,
          colors: colors,
          ageGroup: ageGroup,
          isReference: true,
        );

        final content = [Content.text(prompt)];
        final response = await _geminiImageModel.generateContent(content);

        if (response.inlineDataParts.isNotEmpty) {
          final imageBytes = response.inlineDataParts.first.bytes;
          return _bytesToBase64(imageBytes);
        }

        throw AppException(
          message: response.text ?? 'No character image was generated',
        );
      });

      return Result.success(base64Image);
    } catch (e) {
      return Result.failure(
        AppException(
          message: 'Gemini character image generation failed: ${e.toString()}',
        ),
      );
    }
  }

  /// Generate a story scene image using Gemini 3 Pro Image Preview model
  /// Can optionally include a reference image for character consistency
  Future<Result<String, AppException>> generateStorySceneImageWithGemini({
    required String characterName,
    required String sceneDescription,
    required String setting,
    required AgeGroup ageGroup,
    String? characterReferenceBase64,
  }) async {
    try {
      final base64Image = await AIRetryStrategy.executeWithRetry(() async {
        final prompt = _buildSceneImagePrompt(
          characterName: characterName,
          sceneDescription: sceneDescription,
          setting: setting,
          ageGroup: ageGroup,
        );

        List<Content> content;

        // If we have a character reference image, include it for consistency
        if (characterReferenceBase64 != null) {
          final referenceBytes = _base64ToBytes(characterReferenceBase64);
          content = [
            Content.multi([
              InlineDataPart('image/jpeg', referenceBytes),
              TextPart(
                'Use the character from this reference image. $prompt',
              ),
            ]),
          ];
        } else {
          content = [Content.text(prompt)];
        }

        final response = await _geminiImageModel.generateContent(content);

        if (response.inlineDataParts.isNotEmpty) {
          final imageBytes = response.inlineDataParts.first.bytes;
          return _bytesToBase64(imageBytes);
        }

        throw AppException(
          message: response.text ?? 'No scene image was generated',
        );
      });

      return Result.success(base64Image);
    } catch (e) {
      return Result.failure(
        AppException(
          message: 'Gemini scene image generation failed: ${e.toString()}',
        ),
      );
    }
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
      // Use retry strategy for AI generation
      final eventData = await AIRetryStrategy.executeWithRetry(() async {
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
          throw AppException(message: 'Failed to generate story event');
        }

        // Parse the event from response
        return _parseEventResponse(response.text!, ageGroup);
      });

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

  // Helper methods for image generation

  /// Build prompt for character image generation
  String _buildCharacterImagePrompt({
    required String characterName,
    required CharacterType characterType,
    required List<String> traits,
    required List<String> colors,
    required AgeGroup ageGroup,
    required bool isReference,
  }) {
    final ageRange = _getAgeRangeDescription(ageGroup);
    final styleGuide = _getImageStyleGuide(ageGroup);
    final colorList = colors.join(', ');
    final traitList = traits.join(', ');

    return '''
Create a friendly ${characterType.label} character named $characterName for a children's story.

Character Details:
- Name: $characterName
- Type: ${characterType.label}
- Personality Traits: $traitList
- Preferred Colors: $colorList

Style Requirements:
- ART STYLE: Clash of Clans style - 3D rendered look with bold outlines, exaggerated proportions, chunky/stylized features, vibrant saturated colors, and a playful cartoonish aesthetic
$styleGuide
- Cartoon/illustration style suitable for children aged $ageRange
- Bright, cheerful colors with emphasis on: $colorList
- Friendly and approachable appearance
- Clear, simple design that's easy to recognize
- Full body view, standing or in a welcoming pose
- White or light neutral background
- No scary, dark, or threatening elements

${isReference ? 'REFERENCE IMAGE - This exact character design will be used throughout the story. Make it consistent and memorable.' : ''}

Focus on creating a character that children will love and can easily identify in different scenes.
''';
  }

  /// Build prompt for scene image generation with character
  String _buildSceneImagePrompt({
    required String characterName,
    required String sceneDescription,
    required String setting,
    required AgeGroup ageGroup,
  }) {
    final ageRange = _getAgeRangeDescription(ageGroup);
    final styleGuide = _getImageStyleGuide(ageGroup);

    return '''
Create a story scene illustration showing $characterName[1] in this situation:

Scene: $sceneDescription
Setting: $setting

Style Requirements:
$styleGuide
- Maintain the EXACT appearance of $characterName[1] from the reference image
- The character should be clearly visible and recognizable
- Illustration style suitable for children aged $ageRange
- Bright, vibrant colors that match the story mood
- Clear composition with the character as the focal point
- Background elements should support the scene but not overwhelm
- Age-appropriate visual complexity
- Cheerful and engaging atmosphere
- No scary, violent, or dark elements

The character $characterName[1] must look identical to the reference image while fitting naturally into this scene.
''';
  }

  /// Get age-appropriate image style guidelines
  String _getImageStyleGuide(AgeGroup ageGroup) {
    return switch (ageGroup) {
      AgeGroup.young => '''
- Very simple, rounded shapes and forms
- Bright primary colors (red, blue, yellow, green)
- Large, clear features that are easy to see
- Minimal background details, keep it uncluttered
- Happy, smiling expressions
- Similar to picture book illustrations
- High contrast for easy visibility
''',
      AgeGroup.middle => '''
- More detailed but still cartoon-like
- Vibrant, varied color palette
- Expressive characters with personality
- Interesting but not cluttered backgrounds
- Adventure-themed visual elements
- Similar to animated movie style
- Balanced detail level
''',
      AgeGroup.older => '''
- Detailed illustration style with depth
- Sophisticated but still cheerful color schemes
- Dynamic poses and expressive emotions
- Rich, detailed environments
- Fantasy/adventure visual elements
- Similar to graphic novel or manga style
- Good use of shading and depth
''',
    };
  }

  /// Convert bytes to base64 string with data URL prefix
  String _bytesToBase64(Uint8List bytes) {
    final base64String = base64Encode(bytes);
    return 'data:image/jpeg;base64,$base64String';
  }

  /// Convert base64 string back to bytes
  Uint8List _base64ToBytes(String base64String) {
    // Remove data URL prefix if present
    final base64Data = base64String.startsWith('data:')
        ? base64String.split(',').last
        : base64String;

    return base64Decode(base64Data);
  }

  /// Map CharacterType to ImagenSubjectReferenceType
  ImagenSubjectReferenceType _getSubjectType(CharacterType type) {
    return switch (type) {
      CharacterType.animal => ImagenSubjectReferenceType.animal,
      CharacterType.fantasy => ImagenSubjectReferenceType.animal, // Dragons as creatures
      CharacterType.mythical => ImagenSubjectReferenceType.person, // Wizards as people
      CharacterType.medieval => ImagenSubjectReferenceType.person, // Pirates as people
    };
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