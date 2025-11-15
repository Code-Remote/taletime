import 'package:flutter/material.dart';

/// Text size scale options for dynamic text adjustment
/// Allows users to make text larger or smaller within their age group
enum TextSizeScale {
  small('Small', 0.85),
  medium('Medium', 1.0),
  large('Large', 1.15),
  extraLarge('Extra Large', 1.3);

  final String label;
  final double scaleFactor;

  const TextSizeScale(this.label, this.scaleFactor);

  /// Get display label with icon
  String get displayLabel => label;

  /// Get the next larger size, or null if already at max
  TextSizeScale? get larger {
    final index = TextSizeScale.values.indexOf(this);
    if (index < TextSizeScale.values.length - 1) {
      return TextSizeScale.values[index + 1];
    }
    return null;
  }

  /// Get the next smaller size, or null if already at min
  TextSizeScale? get smaller {
    final index = TextSizeScale.values.indexOf(this);
    if (index > 0) {
      return TextSizeScale.values[index - 1];
    }
    return null;
  }

  /// Convert from string key (for persistence)
  static TextSizeScale fromKey(String key) {
    return TextSizeScale.values.firstWhere(
      (scale) => scale.name == key,
      orElse: () => TextSizeScale.medium,
    );
  }

  /// Convert to string key (for persistence)
  String get key => name;
}

/// Extension to apply text size scaling to TextStyle
extension TextStyleScaling on TextStyle {
  /// Apply a text size scale factor to this TextStyle
  TextStyle applyScale(TextSizeScale scale) {
    return copyWith(
      fontSize: fontSize != null ? fontSize! * scale.scaleFactor : null,
    );
  }
}

/// Extension to apply text size scaling to TextTheme
extension TextThemeScaling on TextTheme {
  /// Apply a text size scale factor to all styles in this TextTheme
  TextTheme applyScale(TextSizeScale scale) {
    return TextTheme(
      displayLarge: displayLarge?.applyScale(scale),
      displayMedium: displayMedium?.applyScale(scale),
      displaySmall: displaySmall?.applyScale(scale),
      headlineLarge: headlineLarge?.applyScale(scale),
      headlineMedium: headlineMedium?.applyScale(scale),
      headlineSmall: headlineSmall?.applyScale(scale),
      titleLarge: titleLarge?.applyScale(scale),
      titleMedium: titleMedium?.applyScale(scale),
      titleSmall: titleSmall?.applyScale(scale),
      bodyLarge: bodyLarge?.applyScale(scale),
      bodyMedium: bodyMedium?.applyScale(scale),
      bodySmall: bodySmall?.applyScale(scale),
      labelLarge: labelLarge?.applyScale(scale),
      labelMedium: labelMedium?.applyScale(scale),
      labelSmall: labelSmall?.applyScale(scale),
    );
  }
}

/// Helper class for text size settings
class TextSizeSettings {
  TextSizeSettings._();

  /// Default text size scale
  static const TextSizeScale defaultScale = TextSizeScale.medium;

  /// Minimum allowed scale factor
  static const double minScaleFactor = 0.85;

  /// Maximum allowed scale factor
  static const double maxScaleFactor = 1.3;

  /// Get scale factor clamped to valid range
  static double clampScaleFactor(double factor) {
    return factor.clamp(minScaleFactor, maxScaleFactor);
  }

  /// Create a custom scale factor (for slider-based adjustment)
  static double customScaleFactor(double sliderValue) {
    // Map slider value (0.0 to 1.0) to scale factor range
    return minScaleFactor + (sliderValue * (maxScaleFactor - minScaleFactor));
  }

  /// Get slider value from scale factor (inverse of customScaleFactor)
  static double scaleFactorToSliderValue(double scaleFactor) {
    final clamped = clampScaleFactor(scaleFactor);
    return (clamped - minScaleFactor) / (maxScaleFactor - minScaleFactor);
  }

  /// Get the closest predefined TextSizeScale for a given scale factor
  static TextSizeScale closestScale(double scaleFactor) {
    final clamped = clampScaleFactor(scaleFactor);

    // Find the closest predefined scale
    TextSizeScale closest = TextSizeScale.medium;
    double minDifference = double.infinity;

    for (final scale in TextSizeScale.values) {
      final difference = (scale.scaleFactor - clamped).abs();
      if (difference < minDifference) {
        minDifference = difference;
        closest = scale;
      }
    }

    return closest;
  }
}
