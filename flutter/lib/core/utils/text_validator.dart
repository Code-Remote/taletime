import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/utils/age_content_filter.dart';

/// Validates and processes generated text for age-appropriate length and complexity
///
/// This utility ensures that AI-generated story content meets the requirements
/// for each age group in terms of word count, sentence structure, and readability.
class TextValidator {
  TextValidator._();

  /// Validate that text meets age-appropriate length requirements
  ///
  /// Returns true if the text is within acceptable bounds for the age group,
  /// false otherwise.
  static bool isValidLength(String text, AgeGroup ageGroup) {
    final wordCount = countWords(text);
    final config = AgeContentFilter.getStoryConfig(ageGroup);

    // Allow some flexibility (±20%) in word count
    final minWords = (config.maxTextLength * 0.8).round();
    final maxWords = (config.maxTextLength * 1.2).round();

    return wordCount >= minWords && wordCount <= maxWords;
  }

  /// Count the number of words in a text string
  static int countWords(String text) {
    if (text.trim().isEmpty) return 0;

    // Split by whitespace and filter out empty strings
    final words = text.trim().split(RegExp(r'\s+'));
    return words.where((word) => word.isNotEmpty).length;
  }

  /// Count the number of sentences in a text string
  static int countSentences(String text) {
    if (text.trim().isEmpty) return 0;

    // Split by sentence-ending punctuation
    final sentences = text.split(RegExp(r'[.!?]+'));
    return sentences.where((sentence) => sentence.trim().isNotEmpty).length;
  }

  /// Get average words per sentence
  static double getAverageWordsPerSentence(String text) {
    final wordCount = countWords(text);
    final sentenceCount = countSentences(text);

    if (sentenceCount == 0) return 0.0;
    return wordCount / sentenceCount;
  }

  /// Validate sentence complexity for age group
  ///
  /// Checks if the average sentence length is appropriate for the age group
  static bool hasAppropriateComplexity(String text, AgeGroup ageGroup) {
    final avgWordsPerSentence = getAverageWordsPerSentence(text);

    return switch (ageGroup) {
      // Young children: 3-7 words per sentence
      AgeGroup.young => avgWordsPerSentence >= 3 && avgWordsPerSentence <= 7,
      // Middle age: 8-12 words per sentence
      AgeGroup.middle => avgWordsPerSentence >= 8 && avgWordsPerSentence <= 12,
      // Older children: 12-18 words per sentence
      AgeGroup.older => avgWordsPerSentence >= 12 && avgWordsPerSentence <= 18,
    };
  }

  /// Truncate text to fit within age-appropriate length
  ///
  /// If the text exceeds the maximum word count, truncate it intelligently
  /// by removing sentences from the end while maintaining proper punctuation.
  static String truncateToLength(String text, AgeGroup ageGroup) {
    final config = AgeContentFilter.getStoryConfig(ageGroup);
    final wordCount = countWords(text);

    if (wordCount <= config.maxTextLength) {
      return text;
    }

    // Split into sentences
    final sentences = text.split(RegExp(r'(?<=[.!?])\s+'));
    final truncated = <String>[];
    var currentWordCount = 0;

    for (final sentence in sentences) {
      final sentenceWordCount = countWords(sentence);

      if (currentWordCount + sentenceWordCount <= config.maxTextLength) {
        truncated.add(sentence);
        currentWordCount += sentenceWordCount;
      } else {
        break;
      }
    }

    return truncated.join(' ').trim();
  }

  /// Expand text to meet minimum length requirements
  ///
  /// If text is too short, returns a suggestion for what to add.
  /// In production, this might trigger a regeneration request.
  static String? getSuggestionForShortText(String text, AgeGroup ageGroup) {
    final config = AgeContentFilter.getStoryConfig(ageGroup);
    final wordCount = countWords(text);
    final minWords = (config.maxTextLength * 0.8).round();

    if (wordCount >= minWords) {
      return null; // Text is fine
    }

    final neededWords = minWords - wordCount;
    return 'Text is too short by approximately $neededWords words. '
           'Consider regenerating with more descriptive details.';
  }

  /// Comprehensive validation that checks all criteria
  ///
  /// Returns a ValidationResult with details about what passed/failed
  static ValidationResult validate(String text, AgeGroup ageGroup) {
    final lengthValid = isValidLength(text, ageGroup);
    final complexityValid = hasAppropriateComplexity(text, ageGroup);
    final contentValid = AgeContentFilter.isContentAppropriate(text, ageGroup);

    return ValidationResult(
      isValid: lengthValid && complexityValid && contentValid,
      lengthValid: lengthValid,
      complexityValid: complexityValid,
      contentValid: contentValid,
      wordCount: countWords(text),
      averageWordsPerSentence: getAverageWordsPerSentence(text),
      ageGroup: ageGroup,
    );
  }
}

/// Result of text validation
class ValidationResult {
  final bool isValid;
  final bool lengthValid;
  final bool complexityValid;
  final bool contentValid;
  final int wordCount;
  final double averageWordsPerSentence;
  final AgeGroup ageGroup;

  const ValidationResult({
    required this.isValid,
    required this.lengthValid,
    required this.complexityValid,
    required this.contentValid,
    required this.wordCount,
    required this.averageWordsPerSentence,
    required this.ageGroup,
  });

  /// Get a human-readable description of validation issues
  String getIssuesDescription() {
    if (isValid) return 'Text passes all validation checks';

    final issues = <String>[];

    if (!lengthValid) {
      final config = AgeContentFilter.getStoryConfig(ageGroup);
      issues.add('Word count ($wordCount) outside acceptable range '
                 '(${(config.maxTextLength * 0.8).round()}-${(config.maxTextLength * 1.2).round()})');
    }

    if (!complexityValid) {
      issues.add('Sentence complexity (avg $averageWordsPerSentence words/sentence) '
                 'not appropriate for age group');
    }

    if (!contentValid) {
      issues.add('Content contains prohibited words for this age group');
    }

    return issues.join('; ');
  }

  @override
  String toString() {
    return 'ValidationResult(isValid: $isValid, wordCount: $wordCount, '
           'avgWordsPerSentence: ${averageWordsPerSentence.toStringAsFixed(1)}, '
           'ageGroup: ${ageGroup.name})';
  }
}
