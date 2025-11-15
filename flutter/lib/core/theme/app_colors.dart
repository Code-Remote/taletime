import 'package:flutter/material.dart';

/// Color palette for TaleTime app
/// Defines colors for different age groups and theme modes
class AppColors {
  AppColors._();

  // Base brand colors
  static const Color primaryBrand = Color(0xFF6B5B95);
  static const Color secondaryBrand = Color(0xFF88D8B0);

  // Age Group: 3-5 years (Bright, saturated colors)
  static const AgeGroupColors youngChild = AgeGroupColors(
    primary: Color(0xFFFF6B6B),        // Bright coral red
    primaryVariant: Color(0xFFFF9F9F),  // Light coral
    secondary: Color(0xFF4ECDC4),       // Bright turquoise
    secondaryVariant: Color(0xFF95E1D3), // Light turquoise
    tertiary: Color(0xFFFFE66D),        // Bright yellow
    background: Color(0xFFFFF5F5),      // Very light pink
    surface: Color(0xFFFFFFFF),         // White
    error: Color(0xFFFF6B6B),           // Same as primary for consistency
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onBackground: Color(0xFF2D3436),     // Dark gray for text
    onSurface: Color(0xFF2D3436),
    onError: Colors.white,
    success: Color(0xFF6BCF7F),         // Bright green
    warning: Color(0xFFFFA502),         // Bright orange
    info: Color(0xFF74B9FF),            // Bright blue
    cardBackground: Color(0xFFFFF9E6),  // Light yellow
    divider: Color(0xFFE0E0E0),
    shadow: Color(0x1A000000),
  );

  // Age Group: 6-8 years (Vibrant but balanced)
  static const AgeGroupColors middleChild = AgeGroupColors(
    primary: Color(0xFF6C5CE7),         // Vibrant purple
    primaryVariant: Color(0xFFA29BFE),  // Light purple
    secondary: Color(0xFF00CEC9),       // Teal
    secondaryVariant: Color(0xFF81ECEC), // Light teal
    tertiary: Color(0xFFFDCB6E),        // Golden yellow
    background: Color(0xFFF5F3FF),      // Very light purple
    surface: Color(0xFFFFFFFF),         // White
    error: Color(0xFFEE5A6F),           // Soft red
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onBackground: Color(0xFF2D3436),
    onSurface: Color(0xFF2D3436),
    onError: Colors.white,
    success: Color(0xFF00B894),         // Emerald green
    warning: Color(0xFFF39C12),         // Orange
    info: Color(0xFF3498DB),            // Sky blue
    cardBackground: Color(0xFFF0F3FF),  // Light purple-white
    divider: Color(0xFFDFE6E9),
    shadow: Color(0x1A5F3E5F),
  );

  // Age Group: 9-12 years (Sophisticated colors)
  static const AgeGroupColors olderChild = AgeGroupColors(
    primary: Color(0xFF5F3E5F),         // Deep purple
    primaryVariant: Color(0xFF8B6B8B),  // Medium purple
    secondary: Color(0xFF2E7D82),       // Deep teal
    secondaryVariant: Color(0xFF4A9CA0), // Medium teal
    tertiary: Color(0xFFD4A574),        // Muted gold
    background: Color(0xFFF9F9FB),      // Off-white
    surface: Color(0xFFFFFFFF),         // White
    error: Color(0xFFD63031),           // Mature red
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onBackground: Color(0xFF2D3436),
    onSurface: Color(0xFF2D3436),
    onError: Colors.white,
    success: Color(0xFF27AE60),         // Forest green
    warning: Color(0xFFE67E22),         // Burnt orange
    info: Color(0xFF2980B9),            // Royal blue
    cardBackground: Color(0xFFF5F5F7),  // Light gray
    divider: Color(0xFFB2BEC3),
    shadow: Color(0x1A2D3436),
  );

  // Dark mode colors (works for all age groups)
  static const AgeGroupColors darkMode = AgeGroupColors(
    primary: Color(0xFF9B88D8),         // Lighter purple
    primaryVariant: Color(0xFFBBA7E8),
    secondary: Color(0xFF66D9D5),       // Lighter teal
    secondaryVariant: Color(0xFF8AE5E1),
    tertiary: Color(0xFFE5C28A),        // Lighter gold
    background: Color(0xFF1E1E2E),      // Dark background
    surface: Color(0xFF2D2D44),         // Dark surface
    error: Color(0xFFFF6B6B),
    onPrimary: Color(0xFF1E1E2E),
    onSecondary: Color(0xFF1E1E2E),
    onBackground: Color(0xFFF5F5F5),
    onSurface: Color(0xFFF5F5F5),
    onError: Colors.white,
    success: Color(0xFF6BCF7F),
    warning: Color(0xFFFFA502),
    info: Color(0xFF74B9FF),
    cardBackground: Color(0xFF35355A),
    divider: Color(0xFF4A4A6A),
    shadow: Color(0x4D000000),
  );

  // Gradient definitions for each age group
  static const List<Color> youngChildGradient = [
    Color(0xFFFF6B6B),
    Color(0xFF4ECDC4),
  ];

  static const List<Color> middleChildGradient = [
    Color(0xFF6C5CE7),
    Color(0xFF00CEC9),
  ];

  static const List<Color> olderChildGradient = [
    Color(0xFF5F3E5F),
    Color(0xFF2E7D82),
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
class AgeGroupColors {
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

  // Convenience getters for Material Design 3 compatibility
  Color get onSurfaceVariant => onSurface;
  Color get outline => divider;
  Color get accent => secondary;

  ColorScheme toColorScheme({Brightness brightness = Brightness.light}) {
    return ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: secondary,
      onSecondary: onSecondary,
      tertiary: tertiary,
      error: error,
      onError: onError,
      background: background,
      onBackground: onBackground,
      surface: surface,
      onSurface: onSurface,
      surfaceVariant: cardBackground,
      onSurfaceVariant: onSurface,
      outline: divider,
      shadow: shadow,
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