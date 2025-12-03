import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';
import 'app_button_themes.dart';
import 'app_card_themes.dart';
import 'app_spacing.dart';
import 'app_animations.dart';
import 'app_widget_themes.dart';
import 'text_size_settings.dart';

/// Main theme configuration for TaleTime app
class AppTheme {
  AppTheme._();

  /// Create theme data for a specific age group
  static ThemeData createTheme({
    required AgeGroup ageGroup,
    bool isDarkMode = false,
    TextSizeScale textScale = TextSizeScale.medium,
  }) {
    final colors = isDarkMode ? ageGroup.darkColors : ageGroup.colors;
    final colorScheme = colors.toColorScheme(
      brightness: isDarkMode ? Brightness.dark : Brightness.light,
    );

    return ThemeData(
      // Color scheme
      colorScheme: colorScheme,
      brightness: colorScheme.brightness,

      // Typography
      textTheme: AppTextStyles.createTextTheme(ageGroup, textScale: textScale),
      primaryTextTheme: AppTextStyles.createTextTheme(ageGroup, textScale: textScale).apply(
        bodyColor: colors.onPrimary,
        displayColor: colors.onPrimary,
      ),

      // Material 3
      useMaterial3: true,

      // Colors
      primaryColor: colors.primary,
      primaryColorLight: colors.primaryVariant,
      primaryColorDark: colors.primary,
      canvasColor: colors.background,
      scaffoldBackgroundColor: colors.background,
      cardColor: colors.cardBackground,
      dividerColor: colors.divider,
      focusColor: colors.primary.withOpacity(0.12),
      hoverColor: colors.primary.withOpacity(0.08),
      highlightColor: colors.primary.withOpacity(0.12),
      splashColor: colors.primary.withOpacity(0.12),
      unselectedWidgetColor: colors.onSurface.withOpacity(0.6),
      disabledColor: colors.onSurface.withOpacity(0.38),
      shadowColor: colors.shadow,

      // Component themes
      appBarTheme: _createAppBarTheme(colors, ageGroup, textScale),
      elevatedButtonTheme: AppButtonThemes.elevatedButtonTheme(ageGroup),
      outlinedButtonTheme: AppButtonThemes.outlinedButtonTheme(ageGroup),
      textButtonTheme: AppButtonThemes.textButtonTheme(ageGroup),
      filledButtonTheme: AppButtonThemes.filledButtonTheme(ageGroup),
      iconButtonTheme: AppButtonThemes.iconButtonTheme(ageGroup),
      floatingActionButtonTheme: AppButtonThemes.floatingActionButtonTheme(ageGroup),
      // cardTheme: AppCardThemes.cardTheme(ageGroup) as CardThemeData,
      // dialogTheme: AppCardThemes.dialogTheme(ageGroup) as DialogThemeData,
      bottomSheetTheme: AppCardThemes.bottomSheetTheme(ageGroup),
      drawerTheme: AppCardThemes.drawerTheme(ageGroup),
      snackBarTheme: AppCardThemes.snackBarTheme(ageGroup),
      chipTheme: _createChipTheme(colors, ageGroup, textScale),
      inputDecorationTheme: _createInputDecorationTheme(colors, ageGroup, textScale),
      switchTheme: _createSwitchTheme(colors, ageGroup),
      checkboxTheme: _createCheckboxTheme(colors, ageGroup),
      radioTheme: _createRadioTheme(colors, ageGroup),
      sliderTheme: _createSliderTheme(colors, ageGroup, textScale),
      progressIndicatorTheme: _createProgressIndicatorTheme(colors),
      dividerTheme: _createDividerTheme(colors, ageGroup),
      navigationBarTheme: _createNavigationBarTheme(colors, ageGroup, textScale),
      navigationRailTheme: _createNavigationRailTheme(colors, ageGroup, textScale),

      // Platform
      platform: TargetPlatform.iOS, // Use iOS-style overscroll
      visualDensity: VisualDensity.adaptivePlatformDensity,

      // Page transitions
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _CustomPageTransitionBuilder(ageGroup),
          TargetPlatform.iOS: _CustomPageTransitionBuilder(ageGroup),
        },
      ),

      // Extensions
      extensions: [
        colors, // Add AgeGroupColors as a theme extension
        AppWidgetThemes.ageSelectorTheme(),
        AppWidgetThemes.storyPageTheme(ageGroup),
        AppWidgetThemes.characterSelectorTheme(ageGroup),
        AppWidgetThemes.choiceButtonTheme(ageGroup),
        AppWidgetThemes.loadingIndicatorTheme(ageGroup),
        AppWidgetThemes.storyTemplateTheme(ageGroup),
        AppWidgetThemes.menuButtonTheme(ageGroup),
        AppWidgetThemes.settingSelectorTheme(ageGroup),
        AppWidgetThemes.progressIndicatorTheme(ageGroup),
        AppWidgetThemes.celebrationTheme(ageGroup),
      ],
    );
  }

  static AppBarTheme _createAppBarTheme(
    AgeGroupColors colors,
    AgeGroup ageGroup,
    TextSizeScale textScale,
  ) {
    return AppBarTheme(
      backgroundColor: colors.background,
      foregroundColor: colors.onBackground,
      elevation: 0,
      scrolledUnderElevation: 4,
      shadowColor: colors.shadow,
      centerTitle: true,
      titleSpacing: AppSpacing.md,
      toolbarHeight: ageGroup == AgeGroup.young ? 64 : 56,
      titleTextStyle: AppTextStyles.createTextTheme(ageGroup, textScale: textScale).headlineMedium,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: colors.background.computeLuminance() > 0.5
            ? Brightness.dark
            : Brightness.light,
      ),
      iconTheme: IconThemeData(
        color: colors.onBackground,
        size: AppSpacing.iconSize(ageGroup),
      ),
    );
  }

  static ChipThemeData _createChipTheme(
    AgeGroupColors colors,
    AgeGroup ageGroup,
    TextSizeScale textScale,
  ) {
    final borderRadius = AppSpacing.borderRadius(ageGroup, size: RadiusSize.small);

    return ChipThemeData(
      backgroundColor: colors.surface,
      deleteIconColor: colors.onSurface,
      disabledColor: colors.onSurface.withOpacity(0.12),
      selectedColor: colors.primary,
      secondarySelectedColor: colors.secondary,
      shadowColor: colors.shadow,
      surfaceTintColor: colors.primary,
      checkmarkColor: colors.onPrimary,
      labelPadding: EdgeInsets.symmetric(
        horizontal: ageGroup == AgeGroup.young ? 12 : 8,
      ),
      padding: EdgeInsets.all(ageGroup == AgeGroup.young ? 8 : 4),
      side: BorderSide(color: colors.divider),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      labelStyle: AppTextStyles.createTextTheme(ageGroup, textScale: textScale).labelMedium!,
      secondaryLabelStyle: AppTextStyles.createTextTheme(ageGroup, textScale: textScale).labelMedium!,
      brightness: colors.background.computeLuminance() > 0.5
          ? Brightness.light
          : Brightness.dark,
    );
  }

  static InputDecorationTheme _createInputDecorationTheme(
    AgeGroupColors colors,
    AgeGroup ageGroup,
    TextSizeScale textScale,
  ) {
    final borderRadius = AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium);
    final textTheme = AppTextStyles.createTextTheme(ageGroup, textScale: textScale);

    return InputDecorationTheme(
      labelStyle: textTheme.labelMedium,
      floatingLabelStyle: textTheme.labelMedium?.copyWith(
        color: colors.primary,
      ),
      helperStyle: AppTextStyles.helperText(ageGroup, textScale: textScale),
      errorStyle: AppTextStyles.errorMessage(ageGroup, textScale: textScale),
      hintStyle: textTheme.bodyMedium?.copyWith(
        color: colors.onSurface.withOpacity(0.6),
      ),
      prefixStyle: textTheme.bodyMedium,
      suffixStyle: textTheme.bodyMedium,
      counterStyle: textTheme.labelSmall,
      filled: true,
      fillColor: colors.surface,
      focusColor: colors.primary.withOpacity(0.05),
      hoverColor: colors.primary.withOpacity(0.02),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: colors.error, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: colors.error, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: colors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: colors.divider),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: colors.divider),
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: ageGroup == AgeGroup.young ? 20 : 16,
        vertical: ageGroup == AgeGroup.young ? 16 : 12,
      ),
    );
  }

  static SwitchThemeData _createSwitchTheme(AgeGroupColors colors, AgeGroup ageGroup) {
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colors.primary;
        }
        return colors.onSurface.withOpacity(0.6);
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colors.primary.withOpacity(0.5);
        }
        return colors.onSurface.withOpacity(0.12);
      }),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashRadius: ageGroup == AgeGroup.young ? 24 : 20,
    );
  }

  static CheckboxThemeData _createCheckboxTheme(AgeGroupColors colors, AgeGroup ageGroup) {
    return CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colors.primary;
        }
        return Colors.transparent;
      }),
      checkColor: WidgetStateProperty.all(colors.onPrimary),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
      ),
      side: BorderSide(
        color: colors.primary,
        width: 2,
      ),
    );
  }

  static RadioThemeData _createRadioTheme(AgeGroupColors colors, AgeGroup ageGroup) {
    return RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colors.primary;
        }
        return colors.onSurface.withOpacity(0.6);
      }),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }

  static SliderThemeData _createSliderTheme(
    AgeGroupColors colors,
    AgeGroup ageGroup,
    TextSizeScale textScale,
  ) {
    return SliderThemeData(
      activeTrackColor: colors.primary,
      inactiveTrackColor: colors.primary.withOpacity(0.3),
      thumbColor: colors.primary,
      overlayColor: colors.primary.withOpacity(0.12),
      valueIndicatorColor: colors.primary,
      valueIndicatorTextStyle: AppTextStyles.createTextTheme(ageGroup, textScale: textScale).labelSmall!.copyWith(
        color: colors.onPrimary,
      ),
      trackHeight: ageGroup == AgeGroup.young ? 8 : 4,
      thumbShape: RoundSliderThumbShape(
        enabledThumbRadius: ageGroup == AgeGroup.young ? 12 : 10,
      ),
    );
  }

  static ProgressIndicatorThemeData _createProgressIndicatorTheme(AgeGroupColors colors) {
    return ProgressIndicatorThemeData(
      color: colors.primary,
      linearTrackColor: colors.primary.withOpacity(0.3),
      circularTrackColor: colors.primary.withOpacity(0.3),
    );
  }

  static DividerThemeData _createDividerTheme(AgeGroupColors colors, AgeGroup ageGroup) {
    return DividerThemeData(
      color: colors.divider,
      thickness: AppSpacing.dividerThickness(ageGroup),
      space: AppSpacing.md,
    );
  }

  static NavigationBarThemeData _createNavigationBarTheme(
    AgeGroupColors colors,
    AgeGroup ageGroup,
    TextSizeScale textScale,
  ) {
    return NavigationBarThemeData(
      backgroundColor: colors.surface,
      indicatorColor: colors.primary.withOpacity(0.2),
      iconTheme: WidgetStateProperty.all(
        IconThemeData(
          size: AppSpacing.iconSize(ageGroup),
        ),
      ),
      labelTextStyle: WidgetStateProperty.all(
        AppTextStyles.createTextTheme(ageGroup, textScale: textScale).labelMedium,
      ),
      height: ageGroup == AgeGroup.young ? 80 : 65,
    );
  }

  static NavigationRailThemeData _createNavigationRailTheme(
    AgeGroupColors colors,
    AgeGroup ageGroup,
    TextSizeScale textScale,
  ) {
    return NavigationRailThemeData(
      backgroundColor: colors.surface,
      selectedIconTheme: IconThemeData(
        color: colors.primary,
        size: AppSpacing.iconSize(ageGroup, type: IconSizeType.large),
      ),
      unselectedIconTheme: IconThemeData(
        color: colors.onSurface.withOpacity(0.6),
        size: AppSpacing.iconSize(ageGroup),
      ),
      selectedLabelTextStyle: AppTextStyles.createTextTheme(ageGroup, textScale: textScale).labelMedium?.copyWith(
        color: colors.primary,
      ),
      unselectedLabelTextStyle: AppTextStyles.createTextTheme(ageGroup, textScale: textScale).labelMedium,
      indicatorColor: colors.primary.withOpacity(0.2),
      minWidth: ageGroup == AgeGroup.young ? 80 : 72,
    );
  }
}

/// Custom page transition builder
class _CustomPageTransitionBuilder extends PageTransitionsBuilder {
  final AgeGroup ageGroup;

  _CustomPageTransitionBuilder(this.ageGroup);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final tween = Tween(begin: const Offset(1.0, 0.0), end: Offset.zero);
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: AppAnimations.preferredCurve(ageGroup),
    );

    return SlideTransition(
      position: tween.animate(curvedAnimation),
      child: child,
    );
  }
}