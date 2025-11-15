import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/features/story/domain/constants/story_constants.dart';
import 'package:taletime/features/story/domain/entities/story_template.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';

/// Integration tests for the complete story setup flow with different age groups
///
/// These tests verify that:
/// 1. Age-appropriate content is displayed for each age group
/// 2. Story structure follows the 9-page requirement
/// 3. Events occur on pages 3 and 6
/// 4. Text complexity and length are age-appropriate
/// 5. Templates and settings are filtered correctly
void main() {
  group('Story Setup Flow - Age Group Integration Tests', () {
    test('Ages 3-5: Story should have simple content and shorter text', () {
      // Arrange
      const ageGroup = AgeGroup.young;
      const expectedSentences = 3;
      const expectedPages = 9;
      final expectedEventPages = [3, 6];

      // Act & Assert
      expect(StoryConstants.totalPages, equals(expectedPages));
      expect(StoryConstants.eventPageNumbers, equals(expectedEventPages));
      expect(StoryConstants.sentencesByAge['ages3to5'], equals(expectedSentences));
      expect(StoryConstants.mustHaveHappyEnding, isTrue);

      // Verify age group properties
      expect(ageGroup.minAge, equals(3));
      expect(ageGroup.maxAge, equals(5));
      expect(ageGroup.label, equals('3-5 years'));
    });

    test('Ages 6-8: Story should have moderate complexity', () {
      // Arrange
      const ageGroup = AgeGroup.middle;
      const expectedSentences = 4;
      const expectedPages = 9;

      // Act & Assert
      expect(StoryConstants.totalPages, equals(expectedPages));
      expect(StoryConstants.sentencesByAge['ages6to8'], equals(expectedSentences));

      // Verify age group properties
      expect(ageGroup.minAge, equals(6));
      expect(ageGroup.maxAge, equals(8));
      expect(ageGroup.label, equals('6-8 years'));
    });

    test('Ages 9-12: Story should have more complex content', () {
      // Arrange
      const ageGroup = AgeGroup.older;
      const expectedSentences = 5;
      const expectedPages = 9;

      // Act & Assert
      expect(StoryConstants.totalPages, equals(expectedPages));
      expect(StoryConstants.sentencesByAge['ages9to12'], equals(expectedSentences));

      // Verify age group properties
      expect(ageGroup.minAge, equals(9));
      expect(ageGroup.maxAge, equals(12));
      expect(ageGroup.label, equals('9-12 years'));
    });

    test('Story structure is validated correctly', () {
      // Verify correct page counts
      expect(StoryConstants.isValidStoryStructure(9), isTrue);
      expect(StoryConstants.isValidStoryStructure(5), isFalse);
      expect(StoryConstants.isValidStoryStructure(10), isFalse);
    });

    test('Event pages are identified correctly', () {
      // Event pages should be pages 3 and 6 (0-indexed)
      expect(StoryConstants.isEventPage(3), isTrue);
      expect(StoryConstants.isEventPage(6), isTrue);

      // Non-event pages
      expect(StoryConstants.isEventPage(0), isFalse);
      expect(StoryConstants.isEventPage(1), isFalse);
      expect(StoryConstants.isEventPage(2), isFalse);
      expect(StoryConstants.isEventPage(4), isFalse);
      expect(StoryConstants.isEventPage(5), isFalse);
      expect(StoryConstants.isEventPage(7), isFalse);
      expect(StoryConstants.isEventPage(8), isFalse);
    });

    test('Page navigation works correctly', () {
      // Next page
      expect(StoryConstants.getNextPage(0), equals(1));
      expect(StoryConstants.getNextPage(3), equals(4));
      expect(StoryConstants.getNextPage(7), equals(8));
      expect(StoryConstants.getNextPage(8), isNull); // Last page

      // Previous page
      expect(StoryConstants.getPreviousPage(1), equals(0));
      expect(StoryConstants.getPreviousPage(5), equals(4));
      expect(StoryConstants.getPreviousPage(8), equals(7));
      expect(StoryConstants.getPreviousPage(0), isNull); // First page
    });

    test('Page numbering displays correctly', () {
      expect(StoryConstants.getDisplayPageNumber(0), equals(1));
      expect(StoryConstants.getDisplayPageNumber(3), equals(4));
      expect(StoryConstants.getDisplayPageNumber(8), equals(9));

      expect(StoryConstants.getPageNumberFromDisplay(1), equals(0));
      expect(StoryConstants.getPageNumberFromDisplay(4), equals(3));
      expect(StoryConstants.getPageNumberFromDisplay(9), equals(8));

      expect(StoryConstants.getPageNumberingText(0), equals('Page 1 of 9'));
      expect(StoryConstants.getPageNumberingText(3), equals('Page 4 of 9'));
      expect(StoryConstants.getPageNumberingText(8), equals('Page 9 of 9'));
    });

    test('Last page is identified correctly', () {
      expect(StoryConstants.isLastPage(8), isTrue);
      expect(StoryConstants.isLastPage(0), isFalse);
      expect(StoryConstants.isLastPage(3), isFalse);
      expect(StoryConstants.isLastPage(7), isFalse);
    });
  });

  group('Story Template Tests - Age Filtering', () {
    test('Templates are available for appropriate age groups', () {
      const youngAge = AgeGroup.young; // 3-5
      const middleAge = AgeGroup.middle; // 6-8
      const olderAge = AgeGroup.older; // 9-12

      for (final template in StoryTemplateConstants.defaultTemplates) {
        // All templates should be available for their minimum age and above
        if (template.minAge <= youngAge.minAge) {
          expect(template.isAvailableForAge(youngAge), isTrue,
              reason: 'Template ${template.id} should be available for young age');
        }

        if (template.minAge <= middleAge.minAge) {
          expect(template.isAvailableForAge(middleAge), isTrue,
              reason: 'Template ${template.id} should be available for middle age');
        }

        if (template.minAge <= olderAge.minAge) {
          expect(template.isAvailableForAge(olderAge), isTrue,
              reason: 'Template ${template.id} should be available for older age');
        }
      }
    });

    test('Template keywords filter options by age', () {
      const youngAge = AgeGroup.young; // 3-5
      const olderAge = AgeGroup.older; // 9-12

      final template = StoryTemplateConstants.defaultTemplates.first;
      final keyword = template.keywords.first;

      // Younger age groups should get fewer options
      final youngOptions = keyword.getOptionsForAge(youngAge);
      final olderOptions = keyword.getOptionsForAge(olderAge);

      if (keyword.minAge > youngAge.minAge) {
        expect(youngOptions.length, lessThanOrEqualTo(3),
            reason: 'Younger age should get max 3 options for higher min age keywords');
      }

      // Older age should get all options
      expect(olderOptions.length, equals(keyword.options.length),
          reason: 'Older age should get all options');
    });

    test('Template story generation replaces all keywords', () {
      final template = StoryTemplateConstants.defaultTemplates[0]; // discovery template

      final selectedValues = {
        'CHARACTER': 'brave hero',
        'OBJECT': 'magic amulet',
        'ABILITY': 'fly through the air',
      };

      final generatedStory = template.generateStory(selectedValues);

      // Generated story should not contain any keyword placeholders
      expect(generatedStory.contains('[CHARACTER]'), isFalse);
      expect(generatedStory.contains('[OBJECT]'), isFalse);
      expect(generatedStory.contains('[ABILITY]'), isFalse);

      // Generated story should contain the selected values
      expect(generatedStory.contains('brave hero'), isTrue);
      expect(generatedStory.contains('magic amulet'), isTrue);
      expect(generatedStory.contains('fly through the air'), isTrue);
    });

    test('Template uses default options when none selected', () {
      final template = StoryTemplateConstants.defaultTemplates[0];

      final generatedStory = template.generateStory({});

      // Should use first option for each keyword as default
      expect(generatedStory.contains('[CHARACTER]'), isFalse);
      expect(generatedStory.contains('[OBJECT]'), isFalse);
      expect(generatedStory.contains('[ABILITY]'), isFalse);
    });

    test('All default templates have required structure', () {
      for (final template in StoryTemplateConstants.defaultTemplates) {
        // Each template should have an id
        expect(template.id, isNotEmpty);

        // Each template should have a template string
        expect(template.template, isNotEmpty);

        // Each template should have at least one keyword
        expect(template.keywords, isNotEmpty);

        // Each keyword should have valid structure
        for (final keyword in template.keywords) {
          expect(keyword.key, isNotEmpty);
          expect(keyword.display, isNotEmpty);
          expect(keyword.options, isNotEmpty);
          expect(keyword.options.length, greaterThan(0));
        }
      }
    });
  });

  group('Age Group Content Settings Tests', () {
    test('Young age (3-5) has appropriate content settings', () {
      const ageGroup = AgeGroup.young;

      // Verify content characteristics
      expect(ageGroup.minAge, equals(3));
      expect(ageGroup.maxAge, equals(5));
      expect(ageGroup.label, equals('3-5 years'));

      // Story constants for young age
      expect(StoryConstants.sentencesByAge['ages3to5'], equals(3));
    });

    test('Middle age (6-8) has appropriate content settings', () {
      const ageGroup = AgeGroup.middle;

      expect(ageGroup.minAge, equals(6));
      expect(ageGroup.maxAge, equals(8));
      expect(ageGroup.label, equals('6-8 years'));

      expect(StoryConstants.sentencesByAge['ages6to8'], equals(4));
    });

    test('Older age (9-12) has appropriate content settings', () {
      const ageGroup = AgeGroup.older;

      expect(ageGroup.minAge, equals(9));
      expect(ageGroup.maxAge, equals(12));
      expect(ageGroup.label, equals('9-12 years'));

      expect(StoryConstants.sentencesByAge['ages9to12'], equals(5));
    });

    test('Sentence count increases with age', () {
      final youngSentences = StoryConstants.sentencesByAge['ages3to5']!;
      final middleSentences = StoryConstants.sentencesByAge['ages6to8']!;
      final olderSentences = StoryConstants.sentencesByAge['ages9to12']!;

      expect(middleSentences, greaterThan(youngSentences));
      expect(olderSentences, greaterThan(middleSentences));
    });

    test('All sentence counts are within valid range', () {
      for (final count in StoryConstants.sentencesByAge.values) {
        expect(count, greaterThanOrEqualTo(StoryConstants.minSentencesPerPage));
        expect(count, lessThanOrEqualTo(StoryConstants.maxSentencesPerPage));
      }
    });
  });

  group('Story Ending Requirements Tests', () {
    test('Happy ending is required for all stories', () {
      expect(StoryConstants.mustHaveHappyEnding, isTrue);
      expect(StoryConstants.happyEndingGuideline, isNotEmpty);
      expect(
        StoryConstants.happyEndingGuideline.toLowerCase(),
        contains('happy'),
      );
      expect(
        StoryConstants.happyEndingGuideline.toLowerCase(),
        contains('positive'),
      );
    });
  });

  group('Story Flow Validation Tests', () {
    test('Complete story flow validates correctly', () {
      // A valid story should:
      // 1. Have 9 pages
      expect(StoryConstants.isValidStoryStructure(9), isTrue);

      // 2. Have events on pages 3 and 6
      expect(StoryConstants.eventPageNumbers, equals([3, 6]));
      expect(StoryConstants.choicesPerEvent, equals(2));

      // 3. Have a happy ending (last page)
      expect(StoryConstants.isLastPage(8), isTrue);
      expect(StoryConstants.mustHaveHappyEnding, isTrue);
    });

    test('Story progression follows correct sequence', () {
      // Pages 0-2: Initial story
      expect(StoryConstants.isEventPage(0), isFalse);
      expect(StoryConstants.isEventPage(1), isFalse);
      expect(StoryConstants.isEventPage(2), isFalse);

      // Page 3: First event
      expect(StoryConstants.isEventPage(3), isTrue);
      expect(StoryConstants.firstEventPage, equals(3));

      // Pages 4-5: Story continuation
      expect(StoryConstants.isEventPage(4), isFalse);
      expect(StoryConstants.isEventPage(5), isFalse);

      // Page 6: Second event
      expect(StoryConstants.isEventPage(6), isTrue);
      expect(StoryConstants.secondEventPage, equals(6));

      // Pages 7-8: Conclusion with happy ending
      expect(StoryConstants.isEventPage(7), isFalse);
      expect(StoryConstants.isEventPage(8), isFalse);
      expect(StoryConstants.isLastPage(8), isTrue);
    });

    test('All age groups follow same story structure', () {
      // All age groups should have 9 pages
      expect(StoryConstants.totalPages, equals(9));

      // All age groups should have events on pages 3 and 6
      expect(StoryConstants.eventPageNumbers, equals([3, 6]));

      // All stories must have happy endings
      expect(StoryConstants.mustHaveHappyEnding, isTrue);

      // Only text complexity varies by age
      expect(StoryConstants.sentencesByAge['ages3to5'], equals(3));
      expect(StoryConstants.sentencesByAge['ages6to8'], equals(4));
      expect(StoryConstants.sentencesByAge['ages9to12'], equals(5));
    });
  });
}
