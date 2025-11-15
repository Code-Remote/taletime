import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_spacing.dart';

/// Card and container themes for TaleTime app
class AppCardThemes {
  AppCardThemes._();

  // Create card theme for specific age group
  static CardTheme cardTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final borderRadius = AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium);
    final elevation = AppSpacing.elevation(ageGroup, level: ElevationLevel.medium);

    return CardTheme(
      color: colors.cardBackground,
      shadowColor: colors.shadow,
      elevation: elevation,
      margin: EdgeInsets.all(AppSpacing.xs),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      clipBehavior: Clip.antiAlias,
    );
  }

  // Story card decoration
  static BoxDecoration storyCardDecoration(AgeGroup ageGroup, {bool isSelected = false}) {
    final colors = ageGroup.colors;
    final borderRadius = AppSpacing.borderRadius(ageGroup, size: RadiusSize.large);

    return BoxDecoration(
      color: isSelected ? colors.primaryVariant.withOpacity(0.1) : colors.cardBackground,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: isSelected ? colors.primary : colors.divider,
        width: isSelected ? 3 : 1,
      ),
      boxShadow: [
        BoxShadow(
          color: colors.shadow,
          blurRadius: isSelected ? 12 : 6,
          offset: const Offset(0, 4),
          spreadRadius: isSelected ? 2 : 0,
        ),
      ],
    );
  }

  // Character card decoration
  static BoxDecoration characterCardDecoration(AgeGroup ageGroup, {
    bool isSelected = false,
    String? characterType,
  }) {
    final colors = ageGroup.colors;
    final borderRadius = AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium);
    final characterColor = characterType != null
        ? AppColors.characterTypeColors[characterType] ?? colors.primary
        : colors.primary;

    return BoxDecoration(
      color: colors.surface,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: isSelected ? characterColor : colors.divider,
        width: isSelected ? 4 : 2,
      ),
      boxShadow: [
        BoxShadow(
          color: characterColor.withOpacity(isSelected ? 0.4 : 0.2),
          blurRadius: isSelected ? 16 : 8,
          offset: const Offset(0, 4),
          spreadRadius: isSelected ? 2 : 0,
        ),
      ],
    );
  }

  // Setting card decoration
  static BoxDecoration settingCardDecoration(AgeGroup ageGroup, {
    bool isSelected = false,
    String? settingType,
  }) {
    final colors = ageGroup.colors;
    final borderRadius = AppSpacing.borderRadius(ageGroup, size: RadiusSize.large);
    final settingColor = settingType != null
        ? AppColors.settingColors[settingType] ?? colors.secondary
        : colors.secondary;

    return BoxDecoration(
      gradient: LinearGradient(
        colors: [
          settingColor.withOpacity(0.8),
          settingColor.withOpacity(0.4),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: isSelected ? colors.primary : Colors.transparent,
        width: 3,
      ),
      boxShadow: [
        BoxShadow(
          color: settingColor.withOpacity(0.4),
          blurRadius: 12,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  // Choice card decoration (for story events)
  static BoxDecoration choiceCardDecoration(AgeGroup ageGroup, {bool isHovered = false}) {
    final colors = ageGroup.colors;
    final borderRadius = AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium);

    return BoxDecoration(
      color: isHovered
          ? colors.primaryVariant.withOpacity(0.1)
          : colors.cardBackground,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: isHovered ? colors.primary : colors.divider,
        width: isHovered ? 3 : 2,
      ),
      boxShadow: [
        BoxShadow(
          color: colors.shadow,
          blurRadius: isHovered ? 12 : 6,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  // Dialog theme
  static DialogTheme dialogTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final borderRadius = AppSpacing.borderRadius(ageGroup, size: RadiusSize.large);

    return DialogTheme(
      backgroundColor: colors.surface,
      elevation: AppSpacing.elevation(ageGroup, level: ElevationLevel.high),
      shadowColor: colors.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      alignment: Alignment.center,
      contentTextStyle: TextStyle(
        fontSize: ageGroup == AgeGroup.young ? 16 : 14,
        color: colors.onSurface,
      ),
      titleTextStyle: TextStyle(
        fontSize: ageGroup == AgeGroup.young ? 20 : 18,
        fontWeight: FontWeight.bold,
        color: colors.onSurface,
      ),
    );
  }

  // Bottom sheet theme
  static BottomSheetThemeData bottomSheetTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final borderRadius = AppSpacing.borderRadius(ageGroup, size: RadiusSize.large);

    return BottomSheetThemeData(
      backgroundColor: colors.surface,
      elevation: AppSpacing.elevation(ageGroup, level: ElevationLevel.high),
      shadowColor: colors.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(borderRadius),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      constraints: const BoxConstraints(minWidth: double.infinity),
      modalBackgroundColor: colors.background,
      modalElevation: AppSpacing.elevation(ageGroup, level: ElevationLevel.high),
      showDragHandle: true,
      dragHandleColor: colors.divider,
      dragHandleSize: Size(
        ageGroup == AgeGroup.young ? 60 : 40,
        ageGroup == AgeGroup.young ? 6 : 4,
      ),
    );
  }

  // Navigation drawer theme
  static DrawerThemeData drawerTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;

    return DrawerThemeData(
      backgroundColor: colors.background,
      elevation: AppSpacing.elevation(ageGroup, level: ElevationLevel.high),
      shadowColor: colors.shadow,
      surfaceTintColor: colors.primary.withOpacity(0.05),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(
          right: Radius.circular(0),
        ),
      ),
      width: ageGroup == AgeGroup.young ? 280 : 240,
    );
  }

  // Snackbar theme
  static SnackBarThemeData snackBarTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final borderRadius = AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium);

    return SnackBarThemeData(
      backgroundColor: colors.surface,
      contentTextStyle: TextStyle(
        color: colors.onSurface,
        fontSize: ageGroup == AgeGroup.young ? 16 : 14,
      ),
      actionTextColor: colors.primary,
      disabledActionTextColor: colors.onSurface.withOpacity(0.38),
      elevation: AppSpacing.elevation(ageGroup, level: ElevationLevel.medium),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      width: 400,
    );
  }

  // Container decorations for specific use cases
  static BoxDecoration menuContainerDecoration(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final borderRadius = AppSpacing.borderRadius(ageGroup, size: RadiusSize.xlarge);

    return BoxDecoration(
      gradient: LinearGradient(
        colors: ageGroup == AgeGroup.young
            ? AppColors.youngChildGradient
            : ageGroup == AgeGroup.middle
                ? AppColors.middleChildGradient
                : AppColors.olderChildGradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: [
        BoxShadow(
          color: colors.shadow,
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  // Loading container decoration
  static BoxDecoration loadingContainerDecoration(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final borderRadius = AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium);

    return BoxDecoration(
      color: colors.surface.withOpacity(0.95),
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: [
        BoxShadow(
          color: colors.shadow,
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // Text balloon decoration (for story text overlay)
  static BoxDecoration textBalloonDecoration(AgeGroup ageGroup) {
    final colors = ageGroup.colors;
    final borderRadius = AppSpacing.storyTextBalloonRadius(ageGroup);

    return BoxDecoration(
      color: colors.surface.withOpacity(0.95),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: colors.primary.withOpacity(0.3),
        width: 2,
      ),
      boxShadow: [
        BoxShadow(
          color: colors.shadow.withOpacity(0.3),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // Success/Error/Warning container decorations
  static BoxDecoration statusContainerDecoration(
    AgeGroup ageGroup, {
    required StatusType type,
  }) {
    final colors = ageGroup.colors;
    final borderRadius = AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium);

    Color backgroundColor;
    Color borderColor;

    switch (type) {
      case StatusType.success:
        backgroundColor = colors.success.withOpacity(0.1);
        borderColor = colors.success;
        break;
      case StatusType.error:
        backgroundColor = colors.error.withOpacity(0.1);
        borderColor = colors.error;
        break;
      case StatusType.warning:
        backgroundColor = colors.warning.withOpacity(0.1);
        borderColor = colors.warning;
        break;
      case StatusType.info:
        backgroundColor = colors.info.withOpacity(0.1);
        borderColor = colors.info;
        break;
    }

    return BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: borderColor,
        width: 2,
      ),
    );
  }
}

enum StatusType { success, error, warning, info }