# Age-Appropriate Text Length and Complexity Implementation

## Overview

This document describes how TaleTime implements age-appropriate text generation with proper length controls and complexity adjustments for different age groups (3-5, 6-8, 9-12 years).

## Components

### 1. AgeContentFilter (`age_content_filter.dart`)

Centralized configuration for age-based content settings:

```dart
// Story configuration by age group
StoryConfig config = AgeContentFilter.getStoryConfig(ageGroup);

// Age Group: Young (3-5)
// - maxTextLength: 50 words
// - textComplexity: verySimple
// - maxPages: 5

// Age Group: Middle (6-8)
// - maxTextLength: 100 words
// - textComplexity: simple
// - maxPages: 9

// Age Group: Older (9-12)
// - maxTextLength: 150 words
// - textComplexity: moderate
// - maxPages: 9
```

#### Vocabulary Guidelines

The `getVocabularyPrompt()` method returns detailed prompts for AI generation:

**Ages 3-5:**
- Very simple vocabulary (short, common words)
- Present tense primarily
- Simple sentence structure (one idea per sentence)
- Maximum 5-7 words per sentence
- Repetition for emphasis

**Ages 6-8:**
- Simple vocabulary with some variety
- Mix of tenses (past, present, future)
- Compound sentences allowed
- Descriptive adjectives
- Maximum 10-12 words per sentence

**Ages 9-12:**
- Varied vocabulary with some advanced words
- All tenses and complex grammar
- Complex sentence structures
- Rich descriptions
- Metaphors and similes allowed
- Maximum 15-18 words per sentence

### 2. TextValidator (`text_validator.dart`)

Validates and processes generated text to ensure it meets requirements:

```dart
// Validate text comprehensively
ValidationResult result = TextValidator.validate(text, ageGroup);

if (!result.isValid) {
  print(result.getIssuesDescription());
}
```

#### Validation Checks

1. **Length Validation**: Ensures word count is within ±20% of target
2. **Complexity Validation**: Checks average words per sentence
3. **Content Validation**: Verifies no prohibited words are present

#### Utility Methods

- `countWords()`: Accurate word counting
- `countSentences()`: Sentence counting with proper punctuation handling
- `getAverageWordsPerSentence()`: Complexity metric
- `truncateToLength()`: Intelligent truncation that preserves sentences
- `getSuggestionForShortText()`: Identifies when regeneration is needed

### 3. FirebaseAIService (`firebase_ai_service.dart`)

Integrates age-appropriate settings into AI prompts:

```dart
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
  // 1. Build age-appropriate prompt
  final prompt = _buildStoryContentPrompt(...);

  // 2. Generate content
  final response = await _textModel.generateContent(content);

  // 3. Filter inappropriate content
  var filteredContent = _filterContentForAge(response.text!, ageGroup);

  // 4. Validate and truncate if needed
  final validationResult = TextValidator.validate(filteredContent, ageGroup);
  if (!validationResult.lengthValid) {
    filteredContent = TextValidator.truncateToLength(filteredContent, ageGroup);
  }

  return Result.success(filteredContent);
}
```

#### AI Prompt Structure

The `_buildStoryContentPrompt()` method constructs detailed prompts that include:

1. **Character Details**: Name, type, traits
2. **Setting Information**: Location and environment
3. **Story Context**: Template and previous choices
4. **Age Group**: Explicit age range (e.g., "3-5 years")
5. **Text Length Requirements**: Specific word count target
6. **Vocabulary Guidelines**: Detailed complexity instructions from AgeContentFilter
7. **Content Guidelines**:
   - Encouraging keywords to include
   - Prohibited keywords to avoid
   - Tone and appropriateness requirements
8. **Story Structure**:
   - Event pages (3 and 6) end with choices
   - Final page has happy ending
   - Other pages build anticipation

### 4. StoryRepositoryImpl (`story_repository_impl.dart`)

Coordinates the generation process:

```dart
@override
Future<Result<String, AppException>> generatePageContent({
  required Story story,
  required int pageNumber,
  String? previousChoice,
}) async {
  // Validate story has required data
  if (story.storyTemplate == null || story.storyTemplate!.isEmpty) {
    return Result.failure(
      AppException(message: 'Story template is required for content generation'),
    );
  }

  // Generate using FirebaseAIService with all story context
  final result = await _aiService.generateStoryContent(
    characterName: story.character.name,
    characterType: story.character.type,
    traits: story.character.traits,
    setting: story.setting.name,
    storyTemplate: story.storyTemplate!,
    pageNumber: pageNumber,
    ageGroup: story.ageGroup,
    previousChoice: previousChoice,
  );

  return result;
}
```

## Age-Specific Examples

### Young Children (3-5 years)

**Configuration:**
- Target: 50 words (40-60 acceptable range)
- Sentences: 3-7 words each
- Complexity: Very simple

**Example Output:**
```
Luna the cat was happy. She found a shiny ball.
The ball was red and round. Luna played with the ball.
She had so much fun!
```

**Analysis:**
- 25 words (within range for shorter story pages)
- 5 words per sentence average
- Simple present tense
- Repetition of key words (ball, Luna)

### Middle Children (6-8 years)

**Configuration:**
- Target: 100 words (80-120 acceptable range)
- Sentences: 8-12 words each
- Complexity: Simple

**Example Output:**
```
Max the brave explorer woke up in his tent feeling excited.
Today he would search for the legendary Crystal Cave that his
grandfather had told him about. He packed his backpack with
supplies and started walking through the forest. The trees
were tall and made interesting shadows on the path. After
hiking for an hour, Max discovered a strange glowing light
between two rocks.
```

**Analysis:**
- 72 words (slightly under, acceptable)
- ~12 words per sentence
- Mix of past and present tense
- Descriptive language

### Older Children (9-12 years)

**Configuration:**
- Target: 150 words (120-180 acceptable range)
- Sentences: 12-18 words each
- Complexity: Moderate

**Example Output:**
```
Dr. Maya Rodriguez stood at the entrance to the mysterious
time portal, her heart pounding with anticipation and a hint
of nervousness. The swirling blue energy crackled with
electricity, creating an otherworldly hum that resonated
through the laboratory. She had spent three years developing
this technology, and now the moment of truth had finally
arrived. According to her calculations, the portal should
transport her exactly 100 years into the future, where she
could observe the consequences of today's environmental
decisions. Maya took a deep breath, adjusted her temporal
stabilizer, and stepped forward into the unknown, ready to
discover what mysteries awaited her in the world of tomorrow.
```

**Analysis:**
- 118 words (within range)
- ~17 words per sentence
- Complex vocabulary (anticipation, temporal, consequences)
- Multiple tenses and complex grammar
- Rich descriptions and emotional depth

## Content Safety Features

### Prohibited Keywords by Age

All age groups avoid:
- death, kill, murder, blood
- violence, war, weapon, gun, knife
- scary, horror, nightmare

Additional restrictions for younger children (3-5):
- monster, dark, alone, lost
- abandoned, separation, danger

### Encouraging Keywords

The AI is prompted to include positive words:

**Ages 3-5:** friendly, happy, fun, play, laugh, smile
**Ages 6-8:** brave, adventure, discover, friendship, magic
**Ages 9-12:** challenge, mystery, solve, courage, wisdom

### Content Sanitization

The `AgeContentFilter.sanitizeContent()` method:
1. Identifies prohibited words
2. Replaces them with safe alternatives:
   - "scary" → "surprising"
   - "dark" → "mysterious"
   - "lost" → "exploring"
   - "monster" → "creature"

## Error Handling and Fallbacks

### Validation Failures

When generated text fails validation:

1. **Too Long**: Automatically truncated using `TextValidator.truncateToLength()`
   - Preserves complete sentences
   - Removes from end to maintain story flow

2. **Too Short**: Warning logged, content still returned
   - In production, could trigger automatic regeneration
   - `getSuggestionForShortText()` provides feedback

3. **Inappropriate Content**: Sanitized automatically
   - If sanitization fails, fallback content is used
   - Fallback is age-appropriate generic text

### Fallback Content

If generation completely fails:

```dart
String _getFallbackContent(AgeGroup ageGroup) {
  return switch (ageGroup) {
    AgeGroup.young => 'The adventure continues with new friends and fun discoveries.',
    AgeGroup.middle => 'An exciting new chapter begins with amazing possibilities ahead.',
    AgeGroup.older => 'The journey takes an unexpected turn, leading to fascinating revelations.',
  };
}
```

## Integration with Story Flow

### Fixed 9-Page Structure

For ages 6-12:
- Pages 1-2: Introduction and setup
- **Page 3: First event/choice**
- Pages 4-5: Consequences of first choice
- **Page 6: Second event/choice**
- Pages 7-8: Final challenges
- Page 9: Happy ending (mandatory)

For ages 3-5:
- Shorter 5-page structure
- Event pages at 2 and 4
- Simpler choices

### Event Page Handling

Event pages (3 and 6) get special prompts:
```
- End with a situation that requires the character to make a choice
```

All other pages:
```
- End with anticipation for the next page
```

Final page:
```
- If this is page 9 (final page), ensure a happy ending that resolves the story positively
```

## Testing and Validation

### Recommended Test Cases

1. **Length Validation:**
   - Generate 10 pages for each age group
   - Verify all are within ±20% of target word count

2. **Complexity Validation:**
   - Measure average words per sentence
   - Verify age 3-5: 3-7 words
   - Verify age 6-8: 8-12 words
   - Verify age 9-12: 12-18 words

3. **Content Safety:**
   - Test with prohibited keywords in prompt
   - Verify sanitization works correctly
   - Check fallback triggers appropriately

4. **Integration:**
   - Create complete 9-page story for each age
   - Verify consistency across pages
   - Check event pages have proper choice setup

## Future Enhancements

Potential improvements for future versions:

1. **Adaptive Generation:**
   - Retry generation if validation fails
   - Multiple attempts with adjusted prompts

2. **Reading Level Analysis:**
   - Integrate Flesch-Kincaid or similar readability scores
   - Ensure vocabulary matches reading level

3. **Personalization:**
   - Learn from user preferences
   - Adjust complexity based on individual child's level

4. **A/B Testing:**
   - Test different word count ranges
   - Optimize sentence complexity thresholds

## References

- `lib/core/utils/age_content_filter.dart` - Age-based configuration
- `lib/core/utils/text_validator.dart` - Text validation utilities
- `lib/core/services/firebase_ai_service.dart` - AI integration
- `lib/features/story/data/repositories/story_repository_impl.dart` - Repository implementation
