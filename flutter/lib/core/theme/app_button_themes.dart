import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';
import 'app_spacing.dart';

/// Button themes for TaleTime app
/// Defines button styles for different age groups
class AppButtonThemes {
  AppButtonThemes._();

  // Create button theme data for specific age group
  static ElevatedButtonThemeData elevatedButtonTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final borderRadius = _getBorderRadius(ageGroup);
    final padding = _getButtonPadding(ageGroup);
    final textStyle = AppTextStyles.buttonText(ageGroup);

    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: colors.onPrimary,
        backgroundColor: colors.primary,
        disabledForegroundColor: colors.onSurface.withOpacity(0.38),
        disabledBackgroundColor: colors.onSurface.withOpacity(0.12),
        shadowColor: colors.shadow,
        elevation: ageGroup == AgeGroup.young ? 8 : 4,
        textStyle: textStyle,
        padding: padding,
        minimumSize: _getMinimumSize(ageGroup),
        maximumSize: const Size.fromHeight(80),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        enabledMouseCursor: SystemMouseCursors.click,
        disabledMouseCursor: SystemMouseCursors.forbidden,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        tapTargetSize: MaterialTapTargetSize.padded,
        animationDuration: const Duration(milliseconds: 200),
        enableFeedback: true,
        alignment: Alignment.center,
      ),
    );
  }

  static OutlinedButtonThemeData outlinedButtonTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final borderRadius = _getBorderRadius(ageGroup);
    final padding = _getButtonPadding(ageGroup);
    final textStyle = AppTextStyles.buttonText(ageGroup);

    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.primary,
        disabledForegroundColor: colors.onSurface.withOpacity(0.38),
        shadowColor: Colors.transparent,
        textStyle: textStyle,
        padding: padding,
        minimumSize: _getMinimumSize(ageGroup),
        maximumSize: const Size.fromHeight(80),
        side: BorderSide(
          color: colors.primary,
          width: ageGroup == AgeGroup.young ? 3 : 2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        enabledMouseCursor: SystemMouseCursors.click,
        disabledMouseCursor: SystemMouseCursors.forbidden,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        tapTargetSize: MaterialTapTargetSize.padded,
        animationDuration: const Duration(milliseconds: 200),
        enableFeedback: true,
        alignment: Alignment.center,
      ),
    );
  }

  static TextButtonThemeData textButtonTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final borderRadius = _getBorderRadius(ageGroup) - 4;
    final padding = _getTextButtonPadding(ageGroup);
    final textStyle = AppTextStyles.buttonText(ageGroup);

    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.primary,
        disabledForegroundColor: colors.onSurface.withOpacity(0.38),
        shadowColor: Colors.transparent,
        textStyle: textStyle,
        padding: padding,
        minimumSize: _getTextButtonMinimumSize(ageGroup),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        enabledMouseCursor: SystemMouseCursors.click,
        disabledMouseCursor: SystemMouseCursors.forbidden,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        tapTargetSize: MaterialTapTargetSize.padded,
        animationDuration: const Duration(milliseconds: 200),
        enableFeedback: true,
        alignment: Alignment.center,
      ),
    );
  }

  static FilledButtonThemeData filledButtonTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final borderRadius = _getBorderRadius(ageGroup);
    final padding = _getButtonPadding(ageGroup);
    final textStyle = AppTextStyles.buttonText(ageGroup);

    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        foregroundColor: colors.onSecondary,
        backgroundColor: colors.secondary,
        disabledForegroundColor: colors.onSurface.withOpacity(0.38),
        disabledBackgroundColor: colors.onSurface.withOpacity(0.12),
        shadowColor: colors.shadow,
        elevation: ageGroup == AgeGroup.young ? 6 : 2,
        textStyle: textStyle,
        padding: padding,
        minimumSize: _getMinimumSize(ageGroup),
        maximumSize: const Size.fromHeight(80),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        enabledMouseCursor: SystemMouseCursors.click,
        disabledMouseCursor: SystemMouseCursors.forbidden,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        tapTargetSize: MaterialTapTargetSize.padded,
        animationDuration: const Duration(milliseconds: 200),
        enableFeedback: true,
        alignment: Alignment.center,
      ),
    );
  }

  // Special button styles for story-specific actions
  static ButtonStyle storyActionButton(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final borderRadius = _getBorderRadius(ageGroup) + 4;

    return ElevatedButton.styleFrom(
      foregroundColor: colors.onPrimary,
      backgroundColor: colors.secondary,
      shadowColor: colors.shadow,
      elevation: 10,
      textStyle: AppTextStyles.buttonText(ageGroup).copyWith(
        fontSize: ageGroup == AgeGroup.young ? 22 : 18,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: ageGroup == AgeGroup.young ? 32 : 24,
        vertical: ageGroup == AgeGroup.young ? 20 : 16,
      ),
      minimumSize: Size(
        ageGroup == AgeGroup.young ? 150 : 120,
        ageGroup == AgeGroup.young ? 60 : 48,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }

  // Choice button style (for story decision points)
  static ButtonStyle choiceButton(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final borderRadius = _getBorderRadius(ageGroup);

    return ElevatedButton.styleFrom(
      foregroundColor: colors.onSurface,
      backgroundColor: colors.cardBackground,
      shadowColor: colors.shadow,
      elevation: 4,
      textStyle: AppTextStyles.choiceText(ageGroup),
      padding: EdgeInsets.all(ageGroup == AgeGroup.young ? 24 : 16),
      minimumSize: const Size.fromHeight(80),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: BorderSide(
          color: colors.primary.withOpacity(0.3),
          width: 2,
        ),
      ),
    );
  }

  // Character selection button style
  static ButtonStyle characterSelectionButton(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final borderRadius = _getBorderRadius(ageGroup);

    return ElevatedButton.styleFrom(
      foregroundColor: colors.onSurface,
      backgroundColor: colors.surface,
      shadowColor: colors.shadow,
      elevation: 6,
      padding: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: BorderSide(
          color: colors.primary.withOpacity(0.2),
          width: 3,
        ),
      ),
    );
  }

  // Icon button theme
  static IconButtonThemeData iconButtonTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final iconSize = _getIconSize(ageGroup);

    return IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: colors.primary,
        disabledForegroundColor: colors.onSurface.withOpacity(0.38),
        focusColor: colors.primary.withOpacity(0.12),
        hoverColor: colors.primary.withOpacity(0.08),
        highlightColor: colors.primary.withOpacity(0.12),
        shadowColor: Colors.transparent,
        surfaceTintColor: colors.primary,
        iconSize: iconSize,
        minimumSize: Size(iconSize + 16, iconSize + 16),
        maximumSize: Size(iconSize + 24, iconSize + 24),
        padding: const EdgeInsets.all(8),
        alignment: Alignment.center,
        enableFeedback: true,
      ),
    );
  }

  // Floating action button theme
  static FloatingActionButtonThemeData floatingActionButtonTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final size = ageGroup == AgeGroup.young ? 64.0 : 56.0;

    return FloatingActionButtonThemeData(
      foregroundColor: colors.onSecondary,
      backgroundColor: colors.secondary,
      focusColor: colors.secondary.withOpacity(0.12),
      hoverColor: colors.secondary.withOpacity(0.08),
      splashColor: colors.onSecondary.withOpacity(0.12),
      disabledForegroundColor: colors.onSurface.withOpacity(0.38),
      focusElevation: 8,
      hoverElevation: 10,
      highlightElevation: 12,
      enableFeedback: true,
      sizeConstraints: BoxConstraints.tightFor(
        width: size,
        height: size,
      ),
      smallSizeConstraints: BoxConstraints.tightFor(
        width: size * 0.75,
        height: size * 0.75,
      ),
      largeSizeConstraints: BoxConstraints.tightFor(
        width: size * 1.5,
        height: size * 1.5,
      ),
      extendedSizeConstraints: BoxConstraints.tightFor(
        height: size,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(size / 2),
      ),
    );
  }

  // Helper methods
  static double _getBorderRadius(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return 20;
      case AgeGroup.middle:
        return 16;
      case AgeGroup.older:
        return 12;
    }
  }

  static EdgeInsets _getButtonPadding(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const EdgeInsets.symmetric(horizontal: 28, vertical: 18);
      case AgeGroup.middle:
        return const EdgeInsets.symmetric(horizontal: 24, vertical: 14);
      case AgeGroup.older:
        return const EdgeInsets.symmetric(horizontal: 20, vertical: 12);
    }
  }

  static EdgeInsets _getTextButtonPadding(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const EdgeInsets.symmetric(horizontal: 20, vertical: 14);
      case AgeGroup.middle:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 10);
      case AgeGroup.older:
        return const EdgeInsets.symmetric(horizontal: 12, vertical: 8);
    }
  }

  static Size _getMinimumSize(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const Size(100, 56);
      case AgeGroup.middle:
        return const Size(88, 48);
      case AgeGroup.older:
        return const Size(80, 44);
    }
  }

  static Size _getTextButtonMinimumSize(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const Size(80, 48);
      case AgeGroup.middle:
        return const Size(64, 40);
      case AgeGroup.older:
        return const Size(56, 36);
    }
  }

  static double _getIconSize(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return 32;
      case AgeGroup.middle:
        return 28;
      case AgeGroup.older:
        return 24;
    }
  }
}