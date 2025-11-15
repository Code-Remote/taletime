import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_colors.dart';
import 'app_theme.dart';

/// Provider for managing age-based theme switching
class AgeThemeProvider extends ChangeNotifier {
  static const String _ageGroupKey = 'user_age_group';
  static const String _darkModeKey = 'dark_mode_enabled';

  AgeGroup _currentAgeGroup = AgeGroup.middle; // Default
  bool _isDarkMode = false;
  late ThemeData _currentTheme;
  SharedPreferences? _prefs;

  AgeThemeProvider() {
    _currentTheme = AppTheme.createTheme(
      ageGroup: _currentAgeGroup,
      isDarkMode: _isDarkMode,
    );
    _loadPreferences();
  }

  // Getters
  AgeGroup get currentAgeGroup => _currentAgeGroup;
  bool get isDarkMode => _isDarkMode;
  ThemeData get currentTheme => _currentTheme;
  AgeGroupColors get currentColors =>
      _isDarkMode ? _currentAgeGroup.darkColors : _currentAgeGroup.colors;

  /// Load saved preferences
  Future<void> _loadPreferences() async {
    _prefs = await SharedPreferences.getInstance();

    // Load age group
    final savedAgeGroup = _prefs?.getString(_ageGroupKey);
    if (savedAgeGroup != null) {
      _currentAgeGroup = AgeGroup.values.firstWhere(
        (group) => group.key == savedAgeGroup,
        orElse: () => AgeGroup.middle,
      );
    }

    // Load dark mode preference
    _isDarkMode = _prefs?.getBool(_darkModeKey) ?? false;

    // Update theme
    _updateTheme();
  }

  /// Set age group
  Future<void> setAgeGroup(AgeGroup ageGroup) async {
    if (_currentAgeGroup == ageGroup) return;

    _currentAgeGroup = ageGroup;
    await _prefs?.setString(_ageGroupKey, ageGroup.key);
    _updateTheme();
  }

  /// Toggle dark mode
  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    await _prefs?.setBool(_darkModeKey, _isDarkMode);
    _updateTheme();
  }

  /// Set dark mode explicitly
  Future<void> setDarkMode(bool isDark) async {
    if (_isDarkMode == isDark) return;

    _isDarkMode = isDark;
    await _prefs?.setBool(_darkModeKey, _isDarkMode);
    _updateTheme();
  }

  /// Update the current theme
  void _updateTheme() {
    _currentTheme = AppTheme.createTheme(
      ageGroup: _currentAgeGroup,
      isDarkMode: _isDarkMode,
    );
    notifyListeners();
  }

  /// Get theme for specific age group (preview purposes)
  ThemeData getThemeForAgeGroup(AgeGroup ageGroup, {bool? isDarkMode}) {
    return AppTheme.createTheme(
      ageGroup: ageGroup,
      isDarkMode: isDarkMode ?? _isDarkMode,
    );
  }

  /// Check if this is first launch (no age selected)
  Future<bool> isFirstLaunch() async {
    _prefs ??= await SharedPreferences.getInstance();
    return !_prefs!.containsKey(_ageGroupKey);
  }

  /// Clear all preferences (for testing/reset)
  Future<void> clearPreferences() async {
    await _prefs?.remove(_ageGroupKey);
    await _prefs?.remove(_darkModeKey);
    _currentAgeGroup = AgeGroup.middle;
    _isDarkMode = false;
    _updateTheme();
  }

  /// Get age-appropriate settings
  Map<String, dynamic> getAgeSettings() {
    return {
      'ageGroup': _currentAgeGroup,
      'minAge': _currentAgeGroup.minAge,
      'maxAge': _currentAgeGroup.maxAge,
      'label': _currentAgeGroup.label,
      'isDarkMode': _isDarkMode,
      'allowComplexStories': _currentAgeGroup == AgeGroup.older,
      'showAdvancedOptions': _currentAgeGroup != AgeGroup.young,
      'maxStoryPages': _currentAgeGroup == AgeGroup.young ? 5 : 9,
      'enableTextToggle': true,
      'characterGridSize': _currentAgeGroup == AgeGroup.young ? 4 : 8,
    };
  }
}

/// Extension methods for easy access to theme components
extension ThemeExtension on BuildContext {
  /// Get the current age theme provider
  AgeThemeProvider get ageTheme {
    return AgeThemeProvider();
  }

  /// Get current age group
  AgeGroup get currentAgeGroup {
    return ageTheme.currentAgeGroup;
  }

  /// Get age-specific colors
  AgeGroupColors get ageColors {
    return ageTheme.currentColors;
  }

  /// Get custom widget theme extensions
  T? getExtension<T>() {
    return Theme.of(this).extension<T>();
  }
}

/// Helper widget for age-based theme switching
class AgeThemeBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, AgeGroup ageGroup, ThemeData theme) builder;

  const AgeThemeBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: context.ageTheme,
      builder: (context, child) {
        final provider = context.ageTheme;
        return builder(
          context,
          provider.currentAgeGroup,
          provider.currentTheme,
        );
      },
    );
  }
}

/// Widget for previewing themes (useful for settings)
class ThemePreview extends StatelessWidget {
  final AgeGroup ageGroup;
  final bool isDarkMode;
  final Widget child;

  const ThemePreview({
    super.key,
    required this.ageGroup,
    this.isDarkMode = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.createTheme(
      ageGroup: ageGroup,
      isDarkMode: isDarkMode,
    );

    return Theme(
      data: theme,
      child: child,
    );
  }
}