# Image Generation Implementation Guide

## Overview

This document describes the AI-powered image generation implementation for TaleTime, which generates character images and story scene illustrations with character consistency across all 9 story pages.

## Architecture

### Core Components

1. **FirebaseAIService** (`lib/core/services/firebase_ai_service.dart`)
   - Handles all AI generation (text and images)
   - Uses Firebase AI (Vertex AI) with Imagen models
   - Implements character reference system for consistency

2. **StoryRepositoryImpl** (`lib/features/story/data/repositories/story_repository_impl.dart`)
   - Orchestrates story and image generation
   - Integrates character reference into story flow
   - Generates all 9 pages with images

3. **Character Consistency Strategy**
   - Generate reference image when character is created
   - Store as base64 in character.imageUrl
   - Use ImagenSubjectReference for all scene generations
   - Maintain visual consistency across all pages

## Implementation Details

### 1. Firebase AI Service Methods

#### `generateCharacterImage()`
```dart
Future<Result<String, AppException>> generateCharacterImage({
  required String characterName,
  required CharacterType characterType,
  required List<String> traits,
  required List<String> colors,
  required AgeGroup ageGroup,
  required bool isReference,
})
```

**Purpose**: Generates the reference character image
**Returns**: Base64-encoded image string
**Key Features**:
- Age-appropriate visual styling
- Character type-specific prompts
- Trait and color integration
- Reference flag for special handling

#### `generateStorySceneImage()`
```dart
Future<Result<String, AppException>> generateStorySceneImage({
  required String characterReferenceBase64,
  required String characterName,
  required CharacterType characterType,
  required String sceneDescription,
  required String setting,
  required AgeGroup ageGroup,
})
```

**Purpose**: Generates scene images with character consistency
**Returns**: Base64-encoded scene image
**Key Features**:
- Uses character reference for consistency
- Subject customization with ImagenSubjectReference
- Scene description integration
- Setting-appropriate backgrounds

### 2. Prompt Engineering

#### Character Image Prompts
- Character name, type, traits, and colors
- Age-appropriate style guidelines
- Friendly, approachable appearance
- Full body view on neutral background
- Reference marker for consistency

#### Scene Image Prompts
- Character reference notation: `$characterName[1]`
- Scene description from story text
- Setting integration
- Age-appropriate complexity
- Character consistency emphasis

### 3. Age-Appropriate Styling

```dart
String _getImageStyleGuide(AgeGroup ageGroup) {
  return switch (ageGroup) {
    AgeGroup.young => // Simple shapes, bright colors, minimal details
    AgeGroup.middle => // Balanced detail, vibrant colors, expressive
    AgeGroup.older => // Detailed illustration, sophisticated colors
  };
}
```

### 4. Story Generation Flow

```mermaid
graph TD
    A[Start Story Generation] --> B{Character has image?}
    B -->|No| C[Generate Character Reference Image]
    B -->|Yes| D[Use Existing Reference]
    C --> E[Save Character with Image]
    D --> F[Generate Page 0 Content]
    E --> F
    F --> G[Generate Page 0 Image]
    G --> H{More Pages?}
    H -->|Yes| I[Generate Next Page]
    I --> J[Generate Page Image with Reference]
    J --> H
    H -->|No| K[Complete Story with Images]
```

## API Integration (NEEDS FIXING)

### Current Issues

1. **FirebaseAI Initialization**
   ```dart
   // Current (incorrect):
   final ai = FirebaseAI.vertexAI(location: _vertexLocation);
   _vertexAI = FirebaseVertexAI.instance;

   // Should be:
   _firebaseAI = FirebaseAI.vertexAI(location: _vertexLocation);
   ```

2. **SafetySetting Constructor**
   ```dart
   // Current (2 args - incorrect):
   SafetySetting(
     HarmCategory.harassment,
     HarmBlockThreshold.medium,
   )

   // Should be (3 args):
   SafetySetting(
     HarmCategory.harassment,
     HarmBlockThreshold.medium,
     SafetyCategory.text,  // Add this
   )
   ```

3. **ImagenAspectRatio Constants**
   ```dart
   // Current (incorrect):
   aspectRatio: ImagenAspectRatio.ratio16x9,

   // Should be (check actual constants):
   aspectRatio: ImagenAspectRatio.square1x1,
   // or other valid constants
   ```

4. **ImagenInlineImage.bytes Property**
   ```dart
   // Current (may be incorrect):
   final imageBytes = response.images.first.bytes;

   // Need to verify correct property name
   // May be: .data, .imageData, or similar
   ```

5. **ImagenSubjectReference.image Parameter**
   ```dart
   // Current (may be incorrect):
   final subjectReference = ImagenSubjectReference(
     image: referenceBytes,  // Uint8List
     // ...
   );

   // May need to wrap in ImagenInlineImage or similar
   ```

## Testing Checklist

Once API issues are fixed, test:

- [ ] Character reference image generation works
- [ ] Reference image is saved to character entity
- [ ] All 9 story pages generate successfully
- [ ] Each page has a unique scene image
- [ ] Character appears consistent across all images
- [ ] Age-appropriate styling is applied correctly
- [ ] Images load and display in StoryPageWidget
- [ ] Base64 encoding/decoding works correctly
- [ ] Error handling works for failed generations
- [ ] Fallback to placeholder images works

## Performance Considerations

### Current Implementation
- Generates 1 character image + 9 scene images per story
- Total: 10 AI image generation calls
- Each call takes ~5-10 seconds
- Total generation time: ~50-100 seconds

### Optimization Opportunities
1. **Parallel Generation**: Generate images in batches
2. **Caching**: Cache character references
3. **Progressive Loading**: Show placeholder while generating
4. **Background Generation**: Generate images after story text
5. **Retry Logic**: Implement exponential backoff

## Storage

### Base64 Format
- Images stored as base64 strings with data URL prefix
- Format: `data:image/jpeg;base64,<base64-data>`
- Allows storage in SharedPreferences and JSON
- Can be decoded back to Uint8List for display

### Display
- StoryPageWidget decodes base64 for Image.memory()
- Falls back to placeholder if imageUrl is null
- Shows loading indicator during generation

## Error Handling

### Graceful Degradation
- If character image fails: Use default placeholder
- If scene image fails: Log warning, use placeholder
- Continue story generation even if images fail
- User can still read story without images

### Retry Strategy (TODO)
- Implement retry logic for failed generations
- Exponential backoff for rate limiting
- Maximum 3 retries per image
- Clear error messages to user

## Next Steps

1. **Fix API Compatibility**
   - Research firebase_ai v3.5.0 documentation
   - Correct all API calls
   - Test each method individually

2. **Test Image Generation**
   - Create test story
   - Verify all images generate
   - Check character consistency
   - Validate age-appropriate styling

3. **Optimize Performance**
   - Implement parallel generation
   - Add caching layer
   - Optimize prompt length

4. **Add Error Handling**
   - Implement retry logic
   - Add fallback content
   - Improve error messages

5. **Polish UX**
   - Add better loading indicators
   - Show generation progress
   - Allow story reading while images load

## References

- Firebase AI Documentation: https://firebase.google.com/docs/ai-logic
- Imagen API: https://firebase.google.com/docs/ai-logic/generate-images-imagen
- Subject Customization: https://firebase.google.com/docs/ai-logic/edit-images-imagen-subject-customization
- firebase_ai Package: https://pub.dev/packages/firebase_ai
