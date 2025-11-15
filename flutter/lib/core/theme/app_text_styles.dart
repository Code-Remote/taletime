import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'text_size_settings.dart';

/// Text styles for TaleTime app
/// Defines typography for different age groups
class AppTextStyles {
  AppTextStyles._();

  static const String primaryFontFamily = 'Roboto';
  static const String storyFontFamily = 'Georgia'; // For story text

  // Base text theme (can be customized per age group)
  static TextTheme createTextTheme(
    AgeGroup ageGroup, {
    TextSizeScale textScale = TextSizeScale.medium,
  }) {
    final baseTheme = switch (ageGroup) {
      AgeGroup.young => _youngChildTextTheme,
      AgeGroup.middle => _middleChildTextTheme,
      AgeGroup.older => _olderChildTextTheme,
    };

    // Apply text size scaling if not using default medium scale
    if (textScale != TextSizeScale.medium) {
      return baseTheme.applyScale(textScale);
    }

    return baseTheme;
  }

  // Age Group: 3-5 years (Large, simple text)
  static const TextTheme _youngChildTextTheme = TextTheme(
    // Display styles - for big headers
    displayLarge: TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.bold,
      letterSpacing: -0.5,
      height: 1.2,
    ),
    displayMedium: TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.bold,
      letterSpacing: -0.5,
      height: 1.2,
    ),
    displaySmall: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.bold,
      letterSpacing: 0,
      height: 1.2,
    ),
    // Headlines - for section headers
    headlineLarge: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.bold,
      letterSpacing: 0,
      height: 1.3,
    ),
    headlineMedium: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.bold,
      letterSpacing: 0.15,
      height: 1.3,
    ),
    headlineSmall: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.3,
    ),
    // Titles - for cards and list items
    titleLarge: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.15,
      height: 1.4,
    ),
    titleMedium: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.15,
      height: 1.4,
    ),
    titleSmall: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.4,
    ),
    // Body text - for content
    bodyLarge: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.normal,
      letterSpacing: 0.5,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.normal,
      letterSpacing: 0.25,
      height: 1.5,
    ),
    bodySmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.normal,
      letterSpacing: 0.4,
      height: 1.5,
    ),
    // Labels - for buttons and form fields
    labelLarge: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
      height: 1.2,
    ),
    labelMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.2,
    ),
    labelSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.2,
    ),
  );

  // Age Group: 6-8 years (Balanced text sizes)
  static const TextTheme _middleChildTextTheme = TextTheme(
    displayLarge: TextStyle(
      fontSize: 36,
      fontWeight: FontWeight.bold,
      letterSpacing: -0.5,
      height: 1.2,
    ),
    displayMedium: TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.bold,
      letterSpacing: -0.5,
      height: 1.2,
    ),
    displaySmall: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.bold,
      letterSpacing: 0,
      height: 1.2,
    ),
    headlineLarge: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.bold,
      letterSpacing: 0,
      height: 1.3,
    ),
    headlineMedium: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
      letterSpacing: 0.15,
      height: 1.3,
    ),
    headlineSmall: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.3,
    ),
    titleLarge: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.15,
      height: 1.4,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.15,
      height: 1.4,
    ),
    titleSmall: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.4,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.normal,
      letterSpacing: 0.5,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.normal,
      letterSpacing: 0.25,
      height: 1.5,
    ),
    bodySmall: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.normal,
      letterSpacing: 0.4,
      height: 1.5,
    ),
    labelLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
      height: 1.2,
    ),
    labelMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.2,
    ),
    labelSmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.2,
    ),
  );

  // Age Group: 9-12 years (Smaller, more sophisticated text)
  static const TextTheme _olderChildTextTheme = TextTheme(
    displayLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.5,
      height: 1.2,
    ),
    displayMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.5,
      height: 1.2,
    ),
    displaySmall: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.2,
    ),
    headlineLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.3,
    ),
    headlineMedium: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.15,
      height: 1.3,
    ),
    headlineSmall: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      height: 1.3,
    ),
    titleLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.15,
      height: 1.4,
    ),
    titleMedium: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.15,
      height: 1.4,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.4,
    ),
    bodyLarge: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.normal,
      letterSpacing: 0.5,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.normal,
      letterSpacing: 0.25,
      height: 1.5,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.normal,
      letterSpacing: 0.4,
      height: 1.5,
    ),
    labelLarge: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
      height: 1.2,
    ),
    labelMedium: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.2,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.2,
    ),
  );

  // Story-specific text styles
  static TextStyle storyText(
    AgeGroup ageGroup, {
    TextSizeScale textScale = TextSizeScale.medium,
  }) {
    final baseSizes = {
      AgeGroup.young: 20.0,
      AgeGroup.middle: 18.0,
      AgeGroup.older: 16.0,
    };

    return TextStyle(
      fontFamily: storyFontFamily,
      fontSize: baseSizes[ageGroup]! * textScale.scaleFactor,
      fontWeight: FontWeight.normal,
      letterSpacing: 0.3,
      height: 1.6,
    );
  }

  // Button text styles
  static TextStyle buttonText(
    AgeGroup ageGroup, {
    TextSizeScale textScale = TextSizeScale.medium,
  }) {
    final baseSizes = {
      AgeGroup.young: 20.0,
      AgeGroup.middle: 18.0,
      AgeGroup.older: 16.0,
    };

    return TextStyle(
      fontSize: baseSizes[ageGroup]! * textScale.scaleFactor,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.0,
    );
  }

  // Character name styles
  static TextStyle characterName(
    AgeGroup ageGroup, {
    TextSizeScale textScale = TextSizeScale.medium,
  }) {
    final baseSizes = {
      AgeGroup.young: 24.0,
      AgeGroup.middle: 22.0,
      AgeGroup.older: 20.0,
    };

    return TextStyle(
      fontSize: baseSizes[ageGroup]! * textScale.scaleFactor,
      fontWeight: FontWeight.bold,
      letterSpacing: 0.5,
    );
  }

  // Choice button text styles
  static TextStyle choiceText(
    AgeGroup ageGroup, {
    TextSizeScale textScale = TextSizeScale.medium,
  }) {
    final baseSizes = {
      AgeGroup.young: 18.0,
      AgeGroup.middle: 16.0,
      AgeGroup.older: 15.0,
    };

    return TextStyle(
      fontSize: baseSizes[ageGroup]! * textScale.scaleFactor,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.3,
      height: 1.3,
    );
  }

  // Page indicator styles
  static TextStyle pageIndicator(
    AgeGroup ageGroup, {
    TextSizeScale textScale = TextSizeScale.medium,
  }) {
    final baseSizes = {
      AgeGroup.young: 16.0,
      AgeGroup.middle: 14.0,
      AgeGroup.older: 12.0,
    };

    return TextStyle(
      fontSize: baseSizes[ageGroup]! * textScale.scaleFactor,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
    );
  }

  // Error message styles
  static TextStyle errorMessage(
    AgeGroup ageGroup, {
    TextSizeScale textScale = TextSizeScale.medium,
  }) {
    final baseSizes = {
      AgeGroup.young: 16.0,
      AgeGroup.middle: 14.0,
      AgeGroup.older: 13.0,
    };

    return TextStyle(
      fontSize: baseSizes[ageGroup]! * textScale.scaleFactor,
      fontWeight: FontWeight.w500,
      color: ageGroup.colors.error,
    );
  }

  // Helper text styles
  static TextStyle helperText(
    AgeGroup ageGroup, {
    TextSizeScale textScale = TextSizeScale.medium,
  }) {
    final baseSizes = {
      AgeGroup.young: 14.0,
      AgeGroup.middle: 13.0,
      AgeGroup.older: 12.0,
    };

    return TextStyle(
      fontSize: baseSizes[ageGroup]! * textScale.scaleFactor,
      fontWeight: FontWeight.normal,
      letterSpacing: 0.4,
      height: 1.4,
    );
  }

  // Display large style
  static TextStyle displayLarge(
    AgeGroup ageGroup, {
    TextSizeScale textScale = TextSizeScale.medium,
  }) {
    final textTheme = createTextTheme(ageGroup, textScale: textScale);
    return textTheme.displayLarge!;
  }

  // Headline medium style
  static TextStyle headlineMedium(
    AgeGroup ageGroup, {
    TextSizeScale textScale = TextSizeScale.medium,
  }) {
    final textTheme = createTextTheme(ageGroup, textScale: textScale);
    return textTheme.headlineMedium!;
  }

  // Body large style
  static TextStyle bodyLarge(
    AgeGroup ageGroup, {
    TextSizeScale textScale = TextSizeScale.medium,
  }) {
    final textTheme = createTextTheme(ageGroup, textScale: textScale);
    return textTheme.bodyLarge!;
  }
}