import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';
import 'app_animations.dart';
import 'app_card_themes.dart';

/// Custom widget themes for TaleTime story components
class AppWidgetThemes {
  AppWidgetThemes._();

  // Story page widget theme
  static StoryPageTheme storyPageTheme(AgeGroup ageGroup) {
    return StoryPageTheme(
      ageGroup: ageGroup,
      imageHeight: AppSpacing.storyImageHeight,
      imageHeightExpanded: AppSpacing.storyImageHeightExpanded,
      textPadding: AppSpacing.storyTextPadding(ageGroup),
      textStyle: AppTextStyles.storyText(ageGroup),
      pageIndicatorStyle: AppTextStyles.pageIndicator(ageGroup),
      textBalloonDecoration: AppCardThemes.textBalloonDecoration(ageGroup),
      pageFlipDuration: AppAnimations.pageFlipDuration(ageGroup),
      textRevealDuration: AppAnimations.textBalloonAnimation(ageGroup),
    );
  }

  // Character selector widget theme
  static CharacterSelectorTheme characterSelectorTheme(AgeGroup ageGroup) {
    return CharacterSelectorTheme(
      ageGroup: ageGroup,
      gridCrossAxisCount: AppSpacing.characterGridCrossAxisCount(ageGroup),
      gridAspectRatio: AppSpacing.characterGridAspectRatio(ageGroup),
      gridSpacing: AppSpacing.gridSpacing(ageGroup),
      characterCardDecoration: (isSelected, characterType) =>
          AppCardThemes.characterCardDecoration(
        ageGroup,
        isSelected: isSelected,
        characterType: characterType,
      ),
      nameTextStyle: AppTextStyles.characterName(ageGroup),
      revealDuration: AppAnimations.characterRevealDuration(ageGroup),
    );
  }

  // Choice button widget theme (for story events)
  static ChoiceButtonTheme choiceButtonTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;

    return ChoiceButtonTheme(
      ageGroup: ageGroup,
      minHeight: ageGroup == AgeGroup.young ? 100.0 : 80.0,
      textStyle: AppTextStyles.choiceText(ageGroup),
      iconSize: AppSpacing.iconSize(ageGroup, type: IconSizeType.large),
      decoration: (isHovered) => AppCardThemes.choiceCardDecoration(
        ageGroup,
        isHovered: isHovered,
      ),
      hoverColor: colors.primaryVariant.withOpacity(0.1),
      pressedColor: colors.primary.withOpacity(0.2),
    );
  }

  // Loading indicator widget theme
  static LoadingIndicatorTheme loadingIndicatorTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;

    return LoadingIndicatorTheme(
      ageGroup: ageGroup,
      size: ageGroup == AgeGroup.young ? 80.0 : 60.0,
      color: colors.primary,
      secondaryColor: colors.secondary,
      messages: AppAnimations.loadingMessages(ageGroup),
      messageTextStyle: AppTextStyles.helperText(ageGroup),
      animationDuration: AppAnimations.loadingAnimationSpeed(ageGroup),
    );
  }

  // Story template editor theme
  static StoryTemplateTheme storyTemplateTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;

    return StoryTemplateTheme(
      ageGroup: ageGroup,
      baseTextStyle: AppTextStyles.storyText(ageGroup),
      keywordTextStyle: AppTextStyles.storyText(ageGroup).copyWith(
        color: colors.primary,
        fontWeight: FontWeight.bold,
        decoration: TextDecoration.underline,
        decorationColor: colors.primary,
        decorationThickness: 2,
      ),
      highlightColor: colors.primaryVariant.withOpacity(0.2),
      selectionListDecoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(
          AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium),
        ),
        border: Border.all(color: colors.primary, width: 2),
      ),
    );
  }

  // Age selector widget theme
  static AgeSelectorTheme ageSelectorTheme() {
    return AgeSelectorTheme(
      youngChildColors: AppColors.youngChild,
      middleChildColors: AppColors.middleChild,
      olderChildColors: AppColors.olderChild,
      cardHeight: 150.0,
      iconSize: 64.0,
      titleStyle: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      subtitleStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.normal,
      ),
    );
  }

  // Menu button theme
  static MenuButtonTheme menuButtonTheme(AgeGroup ageGroup) {
    return MenuButtonTheme(
      ageGroup: ageGroup,
      minHeight: ageGroup == AgeGroup.young ? 120.0 : 100.0,
      iconSize: AppSpacing.iconSize(ageGroup, type: IconSizeType.xlarge),
      textStyle: AppTextStyles.buttonText(ageGroup),
      decoration: AppCardThemes.menuContainerDecoration(ageGroup),
      animationDuration: AppAnimations.duration(ageGroup, speed: AnimationSpeed.normal),
    );
  }

  // Setting selector widget theme
  static SettingSelectorTheme settingSelectorTheme(AgeGroup ageGroup) {
    return SettingSelectorTheme(
      ageGroup: ageGroup,
      cardSize: ageGroup == AgeGroup.young ? 140.0 : 120.0,
      iconSize: AppSpacing.iconSize(ageGroup, type: IconSizeType.large),
      labelStyle: AppTextStyles.buttonText(ageGroup),
      decoration: (isSelected, settingType) =>
          AppCardThemes.settingCardDecoration(
        ageGroup,
        isSelected: isSelected,
        settingType: settingType,
      ),
    );
  }

  // Progress indicator theme
  static ProgressIndicatorTheme progressIndicatorTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;

    return ProgressIndicatorTheme(
      ageGroup: ageGroup,
      height: ageGroup == AgeGroup.young ? 12.0 : 8.0,
      backgroundColor: colors.divider,
      valueColor: colors.primary,
      secondaryValueColor: colors.secondary,
      borderRadius: BorderRadius.circular(6),
      textStyle: AppTextStyles.pageIndicator(ageGroup),
    );
  }

  // Celebration overlay theme
  static CelebrationTheme celebrationTheme(AgeGroup ageGroup) {
    final colors = ageGroup.colors;

    return CelebrationTheme(
      ageGroup: ageGroup,
      duration: AppAnimations.celebrationDuration(ageGroup),
      confettiColors: [
        colors.primary,
        colors.secondary,
        colors.tertiary,
        colors.success,
        colors.warning,
      ],
      messageTextStyle: AppTextStyles.characterName(ageGroup),
      starSize: ageGroup == AgeGroup.young ? 40.0 : 30.0,
    );
  }
}

// Theme data classes for custom widgets
class StoryPageTheme extends ThemeExtension<StoryPageTheme> {
  final AgeGroup ageGroup;
  final double imageHeight;
  final double imageHeightExpanded;
  final EdgeInsets textPadding;
  final TextStyle textStyle;
  final TextStyle pageIndicatorStyle;
  final BoxDecoration textBalloonDecoration;
  final Duration pageFlipDuration;
  final Duration textRevealDuration;

  const StoryPageTheme({
    required this.ageGroup,
    required this.imageHeight,
    required this.imageHeightExpanded,
    required this.textPadding,
    required this.textStyle,
    required this.pageIndicatorStyle,
    required this.textBalloonDecoration,
    required this.pageFlipDuration,
    required this.textRevealDuration,
  });

  @override
  ThemeExtension<StoryPageTheme> copyWith() => this;

  @override
  ThemeExtension<StoryPageTheme> lerp(ThemeExtension<StoryPageTheme>? other, double t) => this;
}

class CharacterSelectorTheme extends ThemeExtension<CharacterSelectorTheme> {
  final AgeGroup ageGroup;
  final int gridCrossAxisCount;
  final double gridAspectRatio;
  final double gridSpacing;
  final BoxDecoration Function(bool isSelected, String? characterType) characterCardDecoration;
  final TextStyle nameTextStyle;
  final Duration revealDuration;

  const CharacterSelectorTheme({
    required this.ageGroup,
    required this.gridCrossAxisCount,
    required this.gridAspectRatio,
    required this.gridSpacing,
    required this.characterCardDecoration,
    required this.nameTextStyle,
    required this.revealDuration,
  });

  @override
  ThemeExtension<CharacterSelectorTheme> copyWith() => this;

  @override
  ThemeExtension<CharacterSelectorTheme> lerp(ThemeExtension<CharacterSelectorTheme>? other, double t) => this;
}

class ChoiceButtonTheme extends ThemeExtension<ChoiceButtonTheme> {
  final AgeGroup ageGroup;
  final double minHeight;
  final TextStyle textStyle;
  final double iconSize;
  final BoxDecoration Function(bool isHovered) decoration;
  final Color hoverColor;
  final Color pressedColor;

  const ChoiceButtonTheme({
    required this.ageGroup,
    required this.minHeight,
    required this.textStyle,
    required this.iconSize,
    required this.decoration,
    required this.hoverColor,
    required this.pressedColor,
  });

  @override
  ThemeExtension<ChoiceButtonTheme> copyWith() => this;

  @override
  ThemeExtension<ChoiceButtonTheme> lerp(ThemeExtension<ChoiceButtonTheme>? other, double t) => this;
}

class LoadingIndicatorTheme extends ThemeExtension<LoadingIndicatorTheme> {
  final AgeGroup ageGroup;
  final double size;
  final Color color;
  final Color secondaryColor;
  final List<String> messages;
  final TextStyle messageTextStyle;
  final Duration animationDuration;

  const LoadingIndicatorTheme({
    required this.ageGroup,
    required this.size,
    required this.color,
    required this.secondaryColor,
    required this.messages,
    required this.messageTextStyle,
    required this.animationDuration,
  });

  @override
  ThemeExtension<LoadingIndicatorTheme> copyWith() => this;

  @override
  ThemeExtension<LoadingIndicatorTheme> lerp(ThemeExtension<LoadingIndicatorTheme>? other, double t) => this;
}

class StoryTemplateTheme extends ThemeExtension<StoryTemplateTheme> {
  final AgeGroup ageGroup;
  final TextStyle baseTextStyle;
  final TextStyle keywordTextStyle;
  final Color highlightColor;
  final BoxDecoration selectionListDecoration;

  const StoryTemplateTheme({
    required this.ageGroup,
    required this.baseTextStyle,
    required this.keywordTextStyle,
    required this.highlightColor,
    required this.selectionListDecoration,
  });

  @override
  ThemeExtension<StoryTemplateTheme> copyWith() => this;

  @override
  ThemeExtension<StoryTemplateTheme> lerp(ThemeExtension<StoryTemplateTheme>? other, double t) => this;
}

class AgeSelectorTheme extends ThemeExtension<AgeSelectorTheme> {
  final AgeGroupColors youngChildColors;
  final AgeGroupColors middleChildColors;
  final AgeGroupColors olderChildColors;
  final double cardHeight;
  final double iconSize;
  final TextStyle titleStyle;
  final TextStyle subtitleStyle;

  const AgeSelectorTheme({
    required this.youngChildColors,
    required this.middleChildColors,
    required this.olderChildColors,
    required this.cardHeight,
    required this.iconSize,
    required this.titleStyle,
    required this.subtitleStyle,
  });

  @override
  ThemeExtension<AgeSelectorTheme> copyWith() => this;

  @override
  ThemeExtension<AgeSelectorTheme> lerp(ThemeExtension<AgeSelectorTheme>? other, double t) => this;
}

class MenuButtonTheme extends ThemeExtension<MenuButtonTheme> {
  final AgeGroup ageGroup;
  final double minHeight;
  final double iconSize;
  final TextStyle textStyle;
  final BoxDecoration decoration;
  final Duration animationDuration;

  const MenuButtonTheme({
    required this.ageGroup,
    required this.minHeight,
    required this.iconSize,
    required this.textStyle,
    required this.decoration,
    required this.animationDuration,
  });

  @override
  ThemeExtension<MenuButtonTheme> copyWith() => this;

  @override
  ThemeExtension<MenuButtonTheme> lerp(ThemeExtension<MenuButtonTheme>? other, double t) => this;
}

class SettingSelectorTheme extends ThemeExtension<SettingSelectorTheme> {
  final AgeGroup ageGroup;
  final double cardSize;
  final double iconSize;
  final TextStyle labelStyle;
  final BoxDecoration Function(bool isSelected, String? settingType) decoration;

  const SettingSelectorTheme({
    required this.ageGroup,
    required this.cardSize,
    required this.iconSize,
    required this.labelStyle,
    required this.decoration,
  });

  @override
  ThemeExtension<SettingSelectorTheme> copyWith() => this;

  @override
  ThemeExtension<SettingSelectorTheme> lerp(ThemeExtension<SettingSelectorTheme>? other, double t) => this;
}

class ProgressIndicatorTheme extends ThemeExtension<ProgressIndicatorTheme> {
  final AgeGroup ageGroup;
  final double height;
  final Color backgroundColor;
  final Color valueColor;
  final Color secondaryValueColor;
  final BorderRadius borderRadius;
  final TextStyle textStyle;

  const ProgressIndicatorTheme({
    required this.ageGroup,
    required this.height,
    required this.backgroundColor,
    required this.valueColor,
    required this.secondaryValueColor,
    required this.borderRadius,
    required this.textStyle,
  });

  @override
  ThemeExtension<ProgressIndicatorTheme> copyWith() => this;

  @override
  ThemeExtension<ProgressIndicatorTheme> lerp(ThemeExtension<ProgressIndicatorTheme>? other, double t) => this;
}

class CelebrationTheme extends ThemeExtension<CelebrationTheme> {
  final AgeGroup ageGroup;
  final Duration duration;
  final List<Color> confettiColors;
  final TextStyle messageTextStyle;
  final double starSize;

  const CelebrationTheme({
    required this.ageGroup,
    required this.duration,
    required this.confettiColors,
    required this.messageTextStyle,
    required this.starSize,
  });

  @override
  ThemeExtension<CelebrationTheme> copyWith() => this;

  @override
  ThemeExtension<CelebrationTheme> lerp(ThemeExtension<CelebrationTheme>? other, double t) => this;
}