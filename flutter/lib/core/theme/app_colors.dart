import 'package:flutter/material.dart';

/// Color palette for TaleTime app
/// Defines colors for different age groups and theme modes
/// Inspired by warm, storybook aesthetic with cream backgrounds and sage/teal accents
class AppColors {
  AppColors._();

  // Base brand colors - Tale Time storybook aesthetic
  static const Color primaryBrand = Color(0xFF5A9A8B);  // Sage teal
  static const Color secondaryBrand = Color(0xFFD4B896);  // Warm gold

  // Age Group: 3-5 years (Warm, inviting colors for youngest readers)
  static const AgeGroupColors youngChild = AgeGroupColors(
    primary: Color(0xFF5A9A8B),         // Sage teal (main button color)
    primaryVariant: Color(0xFF7AB5A7),  // Lighter sage
    secondary: Color(0xFFD4A574),       // Warm gold/tan
    secondaryVariant: Color(0xFFE8C896), // Light gold
    tertiary: Color(0xFFE8C872),        // Golden yellow for highlights
    background: Color(0xFFF5F0E6),      // Warm cream background
    surface: Color(0xFFFFFFFF),         // White for cards
    error: Color(0xFFD65B5B),           // Soft coral red
    onPrimary: Colors.white,
    onSecondary: Color(0xFF3D3D3D),     // Dark text on gold
    onBackground: Color(0xFF3D3D3D),    // Dark brownish-gray text
    onSurface: Color(0xFF3D3D3D),
    onError: Colors.white,
    success: Color(0xFF6B9B6B),         // Muted forest green
    warning: Color(0xFFE8A54C),         // Warm orange
    info: Color(0xFF6B8B9B),            // Muted teal-blue
    cardBackground: Color(0xFFFAF7F2),  // Very light cream
    divider: Color(0xFFE0D8CC),         // Warm gray divider
    shadow: Color(0x1A3D3D3D),
  );

  // Age Group: 6-8 years (Slightly richer tones)
  static const AgeGroupColors middleChild = AgeGroupColors(
    primary: Color(0xFF4A8A7B),         // Deeper sage teal
    primaryVariant: Color(0xFF6BA597),  // Medium sage
    secondary: Color(0xFFC49A64),       // Richer gold
    secondaryVariant: Color(0xFFD9B886), // Medium gold
    tertiary: Color(0xFFD4B054),        // Rich golden yellow
    background: Color(0xFFF3EDE3),      // Slightly warmer cream
    surface: Color(0xFFFFFFFF),         // White
    error: Color(0xFFCC5252),           // Muted red
    onPrimary: Colors.white,
    onSecondary: Color(0xFF3A3A3A),
    onBackground: Color(0xFF3A3A3A),
    onSurface: Color(0xFF3A3A3A),
    onError: Colors.white,
    success: Color(0xFF5A8A5A),         // Forest green
    warning: Color(0xFFD49545),         // Rich orange
    info: Color(0xFF5A7B8A),            // Slate teal
    cardBackground: Color(0xFFF8F4EE),  // Light cream
    divider: Color(0xFFD8D0C4),         // Warm divider
    shadow: Color(0x1A3A3A3A),
  );

  // Age Group: 9-12 years (Most sophisticated, deeper tones)
  static const AgeGroupColors olderChild = AgeGroupColors(
    primary: Color(0xFF3A7A6B),         // Deep sage teal
    primaryVariant: Color(0xFF5A9585),  // Medium-dark sage
    secondary: Color(0xFFB48A54),       // Deep warm gold
    secondaryVariant: Color(0xFFCCA876), // Medium gold
    tertiary: Color(0xFFC4A044),        // Deep golden
    background: Color(0xFFF0EAE0),      // Warm parchment
    surface: Color(0xFFFFFEFC),         // Off-white
    error: Color(0xFFB84848),           // Deep red
    onPrimary: Colors.white,
    onSecondary: Color(0xFF363636),
    onBackground: Color(0xFF363636),    // Charcoal text
    onSurface: Color(0xFF363636),
    onError: Colors.white,
    success: Color(0xFF4A7A4A),         // Deep forest green
    warning: Color(0xFFC48535),         // Burnt orange
    info: Color(0xFF4A6B7A),            // Deep slate
    cardBackground: Color(0xFFF5F2EC),  // Parchment tint
    divider: Color(0xFFCCC4B8),         // Warm gray
    shadow: Color(0x1A363636),
  );

  // Dark mode colors (warm dark theme matching Tale Time aesthetic)
  static const AgeGroupColors darkMode = AgeGroupColors(
    primary: Color(0xFF7ABAA8),         // Lighter sage teal
    primaryVariant: Color(0xFF9ACCBC),  // Very light sage
    secondary: Color(0xFFE4C68A),       // Light warm gold
    secondaryVariant: Color(0xFFF0D8A8), // Very light gold
    tertiary: Color(0xFFF0D878),        // Light golden
    background: Color(0xFF2A2824),      // Warm dark brown
    surface: Color(0xFF3A3632),         // Warm dark surface
    error: Color(0xFFE87878),           // Soft red
    onPrimary: Color(0xFF2A2824),
    onSecondary: Color(0xFF2A2824),
    onBackground: Color(0xFFF5F2EC),    // Warm off-white text
    onSurface: Color(0xFFF5F2EC),
    onError: Colors.white,
    success: Color(0xFF8ABA8A),         // Soft green
    warning: Color(0xFFE8B868),         // Warm gold
    info: Color(0xFF8AABBA),            // Soft teal
    cardBackground: Color(0xFF454038),  // Warm dark card
    divider: Color(0xFF5A5448),         // Warm dark divider
    shadow: Color(0x4D000000),
  );

  // Gradient definitions for each age group (Tale Time storybook gradients)
  static const List<Color> youngChildGradient = [
    Color(0xFF5A9A8B),  // Sage teal
    Color(0xFFD4A574),  // Warm gold
  ];

  static const List<Color> middleChildGradient = [
    Color(0xFF4A8A7B),  // Deeper sage
    Color(0xFFC49A64),  // Richer gold
  ];

  static const List<Color> olderChildGradient = [
    Color(0xFF3A7A6B),  // Deep sage
    Color(0xFFB48A54),  // Deep gold
  ];

  // Character type colors (consistent across all ages)
  static const Map<String, Color> characterTypeColors = {
    'animal': Color(0xFF8B7355),      // Brown
    'mythical': Color(0xFF9B59B6),    // Purple
    'person': Color(0xFFE74C3C),      // Red
    'robot': Color(0xFF3498DB),       // Blue
  };

  // Story setting colors (consistent across all ages)
  static const Map<String, Color> settingColors = {
    'forest': Color(0xFF27AE60),      // Green
    'castle': Color(0xFF8E44AD),      // Purple
    'space': Color(0xFF2C3E50),       // Dark blue
    'ocean': Color(0xFF3498DB),       // Blue
    'city': Color(0xFF95A5A6),        // Gray
    'desert': Color(0xFFE67E22),      // Orange
    'mountain': Color(0xFF7F8C8D),    // Mountain gray
    'fantasy': Color(0xFFE91E63),     // Pink
  };

  // Semantic colors (consistent but can be overridden)
  static const Color transparent = Colors.transparent;
  static const Color white = Colors.white;
  static const Color black = Colors.black;

  // Overlay colors
  static const Color blackOverlay = Color(0x80000000);
  static const Color whiteOverlay = Color(0x80FFFFFF);
  static const Color lightOverlay = Color(0x1A000000);

  /// Get a semi-transparent dark overlay (for loading screens, modals)
  /// Opacity parameter: 0.0 (transparent) to 1.0 (opaque)
  static Color darkOverlay([double opacity = 0.54]) {
    return black.withOpacity(opacity.clamp(0.0, 1.0));
  }

  /// Get a semi-transparent light overlay (for text on dark backgrounds)
  /// Opacity parameter: 0.0 (transparent) to 1.0 (opaque)
  static Color lightTextOverlay([double opacity = 1.0]) {
    return white.withOpacity(opacity.clamp(0.0, 1.0));
  }

  /// Get a semi-transparent overlay for specific age group
  static Color overlayFor(AgeGroupColors colors, {double opacity = 0.54}) {
    // Use the onBackground color with opacity for context-aware overlays
    return colors.onBackground.withOpacity(opacity.clamp(0.0, 1.0));
  }
}

/// Age group specific color scheme
class AgeGroupColors extends ThemeExtension<AgeGroupColors> {

  const AgeGroupColors({
    required this.primary,
    required this.primaryVariant,
    required this.secondary,
    required this.secondaryVariant,
    required this.tertiary,
    required this.background,
    required this.surface,
    required this.error,
    required this.onPrimary,
    required this.onSecondary,
    required this.onBackground,
    required this.onSurface,
    required this.onError,
    required this.success,
    required this.warning,
    required this.info,
    required this.cardBackground,
    required this.divider,
    required this.shadow,
  });
  final Color primary;
  final Color primaryVariant;
  final Color secondary;
  final Color secondaryVariant;
  final Color tertiary;
  final Color background;
  final Color surface;
  final Color error;
  final Color onPrimary;
  final Color onSecondary;
  final Color onBackground;
  final Color onSurface;
  final Color onError;
  final Color success;
  final Color warning;
  final Color info;
  final Color cardBackground;
  final Color divider;
  final Color shadow;

  // Convenience getters for Material Design 3 compatibility
  Color get onSurfaceVariant => onSurface;
  Color get outline => divider;
  Color get accent => secondary;

  @override
  ThemeExtension<AgeGroupColors> copyWith({
    Color? primary,
    Color? primaryVariant,
    Color? secondary,
    Color? secondaryVariant,
    Color? tertiary,
    Color? background,
    Color? surface,
    Color? error,
    Color? onPrimary,
    Color? onSecondary,
    Color? onBackground,
    Color? onSurface,
    Color? onError,
    Color? success,
    Color? warning,
    Color? info,
    Color? cardBackground,
    Color? divider,
    Color? shadow,
  }) {
    return AgeGroupColors(
      primary: primary ?? this.primary,
      primaryVariant: primaryVariant ?? this.primaryVariant,
      secondary: secondary ?? this.secondary,
      secondaryVariant: secondaryVariant ?? this.secondaryVariant,
      tertiary: tertiary ?? this.tertiary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      error: error ?? this.error,
      onPrimary: onPrimary ?? this.onPrimary,
      onSecondary: onSecondary ?? this.onSecondary,
      onBackground: onBackground ?? this.onBackground,
      onSurface: onSurface ?? this.onSurface,
      onError: onError ?? this.onError,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      cardBackground: cardBackground ?? this.cardBackground,
      divider: divider ?? this.divider,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  ThemeExtension<AgeGroupColors> lerp(ThemeExtension<AgeGroupColors>? other, double t) {
    if (other is! AgeGroupColors) {
      return this;
    }
    return AgeGroupColors(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryVariant: Color.lerp(primaryVariant, other.primaryVariant, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryVariant: Color.lerp(secondaryVariant, other.secondaryVariant, t)!,
      tertiary: Color.lerp(tertiary, other.tertiary, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      error: Color.lerp(error, other.error, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      onBackground: Color.lerp(onBackground, other.onBackground, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }

  ColorScheme toColorScheme({Brightness brightness = Brightness.light}) {
    return ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryVariant,
      onPrimaryContainer: onPrimary,
      secondary: secondary,
      onSecondary: onSecondary,
      secondaryContainer: secondaryVariant,
      onSecondaryContainer: onSecondary,
      tertiary: tertiary,
      onTertiary: onBackground,
      tertiaryContainer: tertiary.withOpacity(0.3),
      onTertiaryContainer: onBackground,
      error: error,
      onError: onError,
      errorContainer: error.withOpacity(0.2),
      onErrorContainer: error,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerHighest: cardBackground,
      surfaceContainerHigh: cardBackground,
      surfaceContainer: surface,
      surfaceContainerLow: background,
      surfaceContainerLowest: background,
      onSurfaceVariant: onSurface,
      outline: divider,
      outlineVariant: divider.withOpacity(0.5),
      shadow: shadow,
      scrim: shadow,
      inverseSurface: onSurface,
      onInverseSurface: surface,
      inversePrimary: primaryVariant,
    );
  }
}

/// Age group enum for theme selection
enum AgeGroup {
  young(3, 5, 'ages_3_5'),
  middle(6, 8, 'ages_6_8'),
  older(9, 12, 'ages_9_12');

  final int minAge;
  final int maxAge;
  final String key;

  const AgeGroup(this.minAge, this.maxAge, this.key);

  String get label => '$minAge-$maxAge years';

  AgeGroupColors get colors {
    switch (this) {
      case AgeGroup.young:
        return AppColors.youngChild;
      case AgeGroup.middle:
        return AppColors.middleChild;
      case AgeGroup.older:
        return AppColors.olderChild;
    }
  }

  AgeGroupColors get darkColors => AppColors.darkMode;
}